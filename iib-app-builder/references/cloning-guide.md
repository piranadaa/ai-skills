# Step-by-Step Runbook: Cloning the IIB Architecture

Use this operational runbook to clone and deploy a new enterprise document acknowledgement application with the exact same functional architecture, backend logic, and Liquid Glass HTML/CSS design.

---

## 1. Google Workspace Environment Setup

### A. Google Drive Folders
Create a dedicated parent folder on Google Drive and three sub-folders:
1. `DOCS/`: Stores uploaded official PDF attachments.
2. `LATE_NOTES/`: Stores generated Late Explanation PDFs.
3. `AUDIT_REPORTS/`: Stores generated immutable Station & Nationwide Completion Audit PDFs.
*Record the 33-character Google Drive Folder IDs for `Constants.gs`.*

### B. Google Sheets Database
1. Create a blank Google Spreadsheet named `[System Name] Database`.
2. Record the Spreadsheet ID from the URL: `https://docs.google.com/spreadsheets/d/<SPREADSHEET_ID>/edit`.

---

## 2. Clasp Project Initialization & File Setup

In your project directory, initialize clasp or create a Google Apps Script project containing the 23 modular files:

```bash
# Initialize clasp project
clasp create --title "My-Enterprise-Ack-App" --type webapp --rootDir ./src
```

Create the 23-file layout:
- **16 Backend Files (`.gs`)**: `Constants.gs`, `Code.gs`, `Auth.gs`, `SharedUtilsService.gs`, `AcknowledgeService.gs`, `IibService.gs`, `EmailService.gs`, `ReminderService.gs`, `GhaPasswordService.gs`, `AuditPdfService.gs`, `StaffService.gs`, `DashboardService.gs`, `ArchiveService.gs`, `AdminActivityService.gs`, `SettingsService.gs`, `Tests.gs`.
- **7 Frontend Files (`.html`)**: `Index.html`, `Acknowledge.html`, `Settings.html`, `Stylesheet.html`, `JavaScript.html`, `SharedUtils.html`, `GS-IIB-Presentation.html`.

---

## 3. Configure `Constants.gs`

Update the configuration block in `Constants.gs` with your IDs and application branding:

```javascript
const CONFIG = {
  APP_TITLE: 'SOP Distribution & Acknowledgement Portal', // Change to your app name
  DB_SHEET_ID: 'YOUR_ACTUAL_DATABASE_SHEET_ID',
  EXTERNAL_STAFF_SHEET_ID: 'YOUR_STAFF_ROSTER_SHEET_ID',
  EXTERNAL_STAFF_SHEET_NAME: 'STAFF_LIST',
  IIB_DISTRIBUTION_GROUP_EMAIL: 'ops-announcement@company.com',

  FOLDERS: {
    DOCS: 'YOUR_DRIVE_DOCS_FOLDER_ID',
    LATE_NOTES: 'YOUR_DRIVE_LATE_NOTES_FOLDER_ID',
    AUDIT_REPORTS: 'YOUR_DRIVE_AUDIT_REPORTS_FOLDER_ID'
  },

  SHEETS: {
    IIB: 'SOPUpdate', // Can be renamed (e.g. SOPUpdate, SafetyBulletins)
    ACK: 'Acknowledgment',
    STAFF: 'Staff',
    SETTINGS: 'Settings',
    ADMIN_LOG: 'AdminActivityLog',
    RECONCILE_TRACKING: 'ReconcileTracking',
    GHA_PASSWORDS: 'GHAPasswords'
  },

  SLA_DAYS: 5,        // Customizable SLA window in calendar days
  CACHE_TTL: 21600
};
```

---

## 4. Database Provisioning & Auto-Initialization

1. In the Apps Script IDE, select `Code.gs`.
2. Run `autoInitializeDatabase()`.
3. Open your Google Spreadsheet and verify that all 7 sheets (`IIBUpdate`, `Acknowledgment`, `Staff`, `Settings`, `AdminActivityLog`, `ReconcileTracking`, `GHAPasswords`) have been created with bold red header rows and frozen top rows.

---

## 5. Roster & Station Sync Configuration

In `StaffService.gs`:
1. Verify column mappings to your company's master staff list (`Email`, `Name`, `Station`, `Role`, `Status`).
2. Adjust the station filtering logic (e.g., domestic stations list, handling remote outstations).
3. Run `syncStaffFromExternalSheet()` to perform the initial ingestion of personnel into the local `Staff` sheet.

---

## 6. Frontend UI Customization

1. **`Index.html`**:
   - Replace `<title>` and brand headers (`GS IIB ACKNOWLEDGEMENT` $\rightarrow$ `YOUR BRAND`).
   - If using a different corporate logo, update the SVG badge in `.logo-wrapper`.
2. **`Stylesheet.html`**:
   - Primary colors can be customized via `:root`:
     - Change `--air-red: #E31E24` to your company's primary color (e.g., `#0052CC` for Blue or `#0F766E` for Teal).
     - Keep the Liquid Glass tokens (`--glass`, `--glass-border`, `--blur: 28px`, `--shadow`) for the signature translucent finish.
3. **`Acknowledge.html`**:
   - Update the masthead text and legal certification disclaimer on the 1-click confirmation card.

---

## 7. Enable Automated Background Triggers

Run `setupReminderTriggers()` from `ReminderService.gs` to register the two essential production cron jobs:
1. **Daily Reminder Scanner (`processDailyReminders`)**: Scheduled every morning at 08:05 Asia/Bangkok. Dispatches direct individual reminder emails to pending crew with same-day deduplication.
2. **Email-Reply ACK Scanner (`processIncomingEmailReplyAcks`)**: Scheduled every 10 minutes. Scans inbox for subject lines matching `IIB-ACK | <DocID> | <Email> | <PIN>` for offline GHA crew.

---

## 8. Web App Deployment & Permissions

1. In Google Apps Script, click **Deploy** $\rightarrow$ **New deployment**.
2. Select type **Web app**.
3. Set configuration:
   - **Description**: `Production v1.0`
   - **Execute as**: `User accessing the web app` (or `Me` for shared service accounts with Zero-Trust `Session.getActiveUser()` validation).
   - **Who has access**: `Anyone within your Google Workspace organization`.
4. Copy the Web App URL (`https://script.google.com/macros/s/.../exec`).

---

## 9. End-to-End Verification Checklist

Perform these 5 smoke tests before general release:
- [ ] **Admin Bulletin Creation**: Open portal as Admin, click "New Bulletin", upload a sample PDF, select station scope, and submit. Verify file appears in Drive `DOCS/` folder and row is written to `IIBUpdate`.
- [ ] **Target Fan-out**: Check `Acknowledgment` sheet. Verify one row is created for each active target staff member with `AckStatus = 'Pending'`.
- [ ] **1-Click Ack**: Open standalone link `https://script.google.com/.../exec?ack=<DocID>` on mobile. Verify PDF loads in embedded viewer, countdown timer displays correctly, and clicking "Acknowledge" transitions to success in < 500ms.
- [ ] **Overdue & Late Reason**: Test acknowledging an expired document. Verify submit button is disabled until a late reason is selected.
- [ ] **Audit Report**: Acknowledge for all staff in a test station. Verify Phase 2 background task automatically generates an official Station Audit PDF and attaches it to `AuditPDF_URL`.
