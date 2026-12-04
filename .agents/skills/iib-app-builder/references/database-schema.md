# Google Sheets Database Schema & Auto-Initialization

This reference defines the 7-tab relational schema in Google Sheets and provides the automated database provisioning script.

---

## 1. Relational Tabs Schema Overview

| # | Sheet Tab Name | Purpose | Primary / Unique Key | Retention / Archival Policy |
|---|----------------|---------|----------------------|-----------------------------|
| 1 | `IIBUpdate` | Master bulletin catalog | `IIBID` | 3 Months active $\rightarrow$ Monthly Archive |
| 2 | `Acknowledgment` | Individual crew compliance log | `(IIBID, UserEmail)` | Linked to parent bulletin lifecycle |
| 3 | `Staff` | Local station staff & role overrides | `Email` (or `Email + Station`) | Maintained live via External Sheet sync |
| 4 | `Settings` | Dynamic application config | `SettingKey` | Permanent key-value store |
| 5 | `AdminActivityLog` | Security & administrative audit trail | `Timestamp + ActorEmail` | 30-Day rolling purge |
| 6 | `ReconcileTracking` | Manual intervention ledger | Row ID | 12-Month rolling stats index |
| 7 | `GHAPasswords` | 6-Digit GHA station passwords | `(IIBID, Station)` | Auto-cleaned on document completion |

---

## 2. Tab Column Definitions & Data Dictionaries

### 1. `IIBUpdate` (Master Bulletin Records)
- **Columns (12)**:
  1. `IIBID` *(String, e.g. "IIB-2026-001")*: Primary document identifier.
  2. `Title` *(String)*: Subject title displayed on portals and emails.
  3. `Description` *(String)*: Operational summary and directive text.
  4. `FileURL` *(String)*: Direct Google Drive URL to the attached official PDF.
  5. `IssuedDate` *(Date/String `YYYY-MM-DD`)*: Base reference date for 5-day SLA calculations.
  6. `Creator` *(String)*: Email of admin who published the bulletin.
  7. `TargetStation` *(String, e.g. "ALL" or "DMK")*: Target station scope.
  8. `Status` *(Enum: `'Active'`, `'Completed'`, `'Archived'`)*: Master lifecycle status.
  9. `TotalTarget` *(Integer)*: Total count of personnel required to acknowledge.
  10. `TotalAck` *(Integer)*: Count of acknowledged + reconciled personnel.
  11. `AuditPDF_URL` *(String)*: Direct Google Drive link to generated immutable completion audit PDF.
  12. `Priority` *(Enum: `'Normal'`, `'Urgent'`)*: Visual priority badge.

### 2. `Acknowledgment` (Individual Crew Compliance)
- **Columns (12)**:
  1. `IIBID` *(String)*: Foreign key referencing `IIBUpdate.IIBID`.
  2. `Title` *(String)*: Document title cached for O(1) reporting.
  3. `UserEmail` *(String)*: Crew Google Workspace email address.
  4. `UserName` *(String)*: Crew full display name.
  5. `Station` *(String, e.g. "DMK")*: Station assigned at time of broadcast.
  6. `AckStatus` *(Enum: `'Pending'`, `'Acknowledged'`, `'Reconciled'`)*: Current acknowledgement state.
  7. `AckDate` *(Date/String)*: Timestamp when acknowledgement was recorded.
  8. `LateStatus` *(Enum: `'On-Time'`, `'Late'`)*: Evaluated against 5-day SLA.
  9. `LateReason` *(String)*: Explanation selected if acknowledged past SLA cutoff.
  10. `NotePDF_URL` *(String)*: Google Drive link to generated Late Explanation PDF.
  11. `ReconciledBy` *(String)*: Admin email if manually cleared.
  12. `ReconcileReason` *(String)*: Justification for manual clearance.

### 3. `Staff` (Station Personnel Roster)
- **Columns (8)**:
  `['Email', 'Name', 'Station', 'Role', 'Status', 'LastUpdated', 'Team', 'VDRStatus']`

### 4. `Settings` (Runtime Key-Value Configuration)
- **Columns (5)**:
  `['SettingKey', 'SettingValue', 'Description', 'UpdatedAt', 'UpdatedBy']`

### 5. `AdminActivityLog` (30-Day Rolling Audit Log)
- **Columns (7)**:
  `['Timestamp', 'ActorEmail', 'ActorRole', 'ActorStation', 'ActionType', 'TargetID', 'Details']`

### 6. `ReconcileTracking` (12-Month Intervention Leaderboard)
- **Columns (9)**:
  `['Timestamp', 'IIBID', 'Station', 'StaffEmail', 'StaffName', 'ActionType', 'ActorEmail', 'Reason', 'EvidenceURL']`

### 7. `GHAPasswords` (6-Digit PINs per Document + Station)
- **Columns (6)**:
  `['IIBID', 'Station', 'Password', 'CreatedAt', 'ExpiresAt', 'Status']`

---

## 3. Automated Database Provisioning Script

Run this function once from the Google Apps Script IDE to provision all 7 sheets with formatted, frozen header rows:

```javascript
/**
 * Auto-Initializes Database Spreadsheet with all 7 sheets, headers, and frozen top rows.
 */
function autoInitializeDatabase() {
  const ss = SpreadsheetApp.openById(CONFIG.DB_SHEET_ID);

  const schemas = [
    {
      name: CONFIG.SHEETS.IIB,
      headers: ['IIBID', 'Title', 'Description', 'FileURL', 'IssuedDate', 'Creator', 'TargetStation', 'Status', 'TotalTarget', 'TotalAck', 'AuditPDF_URL', 'Priority']
    },
    {
      name: CONFIG.SHEETS.ACK,
      headers: ['IIBID', 'Title', 'UserEmail', 'UserName', 'Station', 'AckStatus', 'AckDate', 'LateStatus', 'LateReason', 'NotePDF_URL', 'ReconciledBy', 'ReconcileReason']
    },
    {
      name: CONFIG.SHEETS.STAFF,
      headers: ['Email', 'Name', 'Station', 'Role', 'Status', 'LastUpdated', 'Team', 'VDRStatus']
    },
    {
      name: CONFIG.SHEETS.SETTINGS,
      headers: ['SettingKey', 'SettingValue', 'Description', 'UpdatedAt', 'UpdatedBy']
    },
    {
      name: CONFIG.SHEETS.ADMIN_LOG,
      headers: ['Timestamp', 'ActorEmail', 'ActorRole', 'ActorStation', 'ActionType', 'TargetID', 'Details']
    },
    {
      name: CONFIG.SHEETS.RECONCILE_TRACKING,
      headers: ['Timestamp', 'IIBID', 'Station', 'StaffEmail', 'StaffName', 'ActionType', 'ActorEmail', 'Reason', 'EvidenceURL']
    },
    {
      name: CONFIG.SHEETS.GHA_PASSWORDS,
      headers: ['IIBID', 'Station', 'Password', 'CreatedAt', 'ExpiresAt', 'Status']
    }
  ];

  schemas.forEach(s => {
    let sheet = ss.getSheetByName(s.name);
    if (!sheet) {
      sheet = ss.insertSheet(s.name);
    }
    if (sheet.getLastRow() === 0) {
      sheet.getRange(1, 1, 1, s.headers.length)
        .setValues([s.headers])
        .setFontWeight('bold')
        .setBackground('#E31E24')
        .setFontColor('#FFFFFF');
      sheet.setFrozenRows(1);
    }
  });

  SpreadsheetApp.flush();
  console.log('Database provisioned successfully.');
}
```
