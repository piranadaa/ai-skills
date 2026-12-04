---
name: gs-acknowledgement-system
description: Domain knowledge, 23-file modular GAS architecture, business rules, and blueprint for building or cloning AirAsia GS Acknowledgement (IIB Distribution) and enterprise document compliance systems. Use when modifying GS Acknowledgement or creating a new acknowledgement/bulletin/SOP/policy app in this style.
---

# AirAsia GS Acknowledgement System & Modular App Blueprint

> **Tip:** For copy-ready HTML templates (`Index.html`, `Acknowledge.html`), Liquid Glass CSS design tokens, frontend JavaScript engine, and cloning runbook, activate the **`iib-app-builder`** skill.

## 1. Overview & Stack
Enterprise document distribution, acknowledgement tracking, 5-day SLA enforcement, and multi-station audit web application built on **Google Apps Script (GAS) + Google Sheets (7 tabs) + Google Drive**.

---

## 2. 23-File Modular Architecture (Clasp-Ready)

### Backend (`.gs` — 16 Files)
- **`Constants.gs`**: `CONFIG` (Database Sheet ID, External Master Sheet ID, Drive Folder IDs, Mail Group, 5-day SLA), `STATUS`, `ROLES`, `GLOBAL_KNOWN_ALIASES`, column maps, cache keys.
- **`Code.gs`**: `doGet(e)` router (`?ack=<ID>`, `?settings=1`, portal), `autoInitializeDatabase()`, `cleanDatabaseSheet()` (safe deduplication & orphan cleanup), `getInitialPortalBundle()`.
- **`Auth.gs`**: Zero-trust server-side RBAC (`getRealUserInfo()`, `requireSuperAdmin()`, `requireStationAdmin(station)`), `getAckCols(headers)`.
- **`SharedUtilsService.gs`**: ID normalization (`normalizeIibId`, `matchIibId`), 5-day SLA cutoff (`resolveIibIssuedCutoff_`, `calculateLateStatus`), staff identity helpers (`areSameStaffIdentityByName_`), safe email wrapper (`safeSendEmail_` with daily quota check & retry queue).
- **`AcknowledgeService.gs`**:
  - **Phase 1 (`apiAcknowledge`)**: Sub-second `LockService` single-row write (`setValues`) + optimistic cache update.
  - **Phase 2 (`apiPostAcknowledgeTasks`)**: Async client-triggered call (`setTimeout(..., 50)`) for Late Explanation PDF + Station/ALL Audit PDF generation.
  - **Reconciliation**: `apiManualReconcile` (single staff with PDF evidence) & `apiBulkReconcileStation` (station bulk clearance).
- **`IibService.gs`**: Document creation (`processIIBForm`), Base64 Drive upload, edit, delete, and target station resolution.
- **`EmailService.gs`**: Hybrid broadcast (`ALL` -> 1 email to `CONFIG.IIB_DISTRIBUTION_GROUP_EMAIL` + individual emails to `Admin` & `GHA`; specific stations -> individual emails), PDF attachment, and `mailto:` quick-acknowledge link for `No VDR` GHA staff.
- **`ReminderService.gs`**:
  - `setupReminderTriggers()`: Daily 08:05 trigger (`processDailyReminders`) + 10-minute email reply trigger (`processIncomingEmailReplyAcks`).
  - `processDailyReminders()`: **100% individual direct emails** to pending staff only (never blasts the Mail Group on reminders), same-day deduplication via `getAlreadySentReminderEmailsToday_()` (`CacheService` + `PropertiesService` + Gmail Sent scan), 4.5-minute batch queue (`IIB_DAILY_REMINDER_QUEUE_V3`), and Day-4 Admin escalation alerts.
- **`GhaPasswordService.gs`**: 6-digit PIN per `(IIBID, Station)` in `GHAPasswords` sheet (`getOrCreateGhaAckPin`, `verifyGhaAckPin`), email reply auto-acknowledgement (`processIncomingEmailReplyAcks` matching `IIB-ACK | <ID> | <Email> | <6-digit PIN>`), and `cleanupUnusedGhaPasswords_()`.
- **`AuditPdfService.gs`**: Official Station & ALL-Stations Audit PDFs (`checkCompletionAndAudit`, `generateStationAuditPDF`), Superadmin date override (`apiOverrideAckDate`), `ReconcileTracking` logger, and cached 12-Month Station Intervention Leaderboard (`apiGetAnnualReconcileStats`).
- **`StaffService.gs`**: Merges External Master Sheet (`Type === 'DOM'`, excluding `AAA` and `Pending`/`Resigned`) with local `Staff` sheet (`getMergedStaffData`), Email-first identity matching, DMK deduplication, and station transfer sync (`syncAckRecordsOnStationChange_`).
- **`DashboardService.gs`**: Compact 2D array transport (`Idx` schema) with `CacheService` acceleration (`getCompactDashboardData`).
- **`ArchiveService.gs`**: Monthly 3-month archive (`checkAndRunScheduledBackupAndArchive`) + seamless Archive Bridge (`getCombinedSheetRowsWithArchive_`).
- **`AdminActivityService.gs`**: 30-day rolling audit log (`logAdminActivity`, `purgeOldAdminActivityLogs`).
- **`SettingsService.gs`**: Runtime settings CRUD (`Settings` sheet).
- **`Tests.gs`**: Built-in unit & integration test suite (`runSystemUnitTests`).

### Frontend (`.html` — 6 Files)
- **`Index.html`**: Main SPA shell (`Home`, `All Announcements`, `Acknowledgement Records`, `Staff Directory`, `System Guide`, Admin Modals).
- **`Acknowledge.html`**: Standalone 1-click acknowledgement view (`?ack=<ID>`) with PDF preview, GHA 6-digit PIN input, and late-reason form.
- **`Settings.html`**: Superadmin runtime settings UI (`?settings=1`).
- **`JavaScript.html`**: Client state machine, O(1) index (`getUnifiedStatsSharedIndex_`) for `getUnifiedIIBStats`, optimistic UI updates, Admin 5-day SLA live countdown (`buildAdminTableCountdownHtml`), and custom Liquid Glass `<select>` popover engine (`initLiquidGlassDropdowns`).
- **`Stylesheet.html`**: AirAsia Red (`#E11D48`) & Slate corporate theme + Liquid Glass translucent surfaces.
- **`SharedUtils.html`**: Isomorphic ID/station/date normalization helpers.

---

## 3. Database Schema (7 Tabs in Google Sheets)
1. **`IIBUpdate`**: `['IIBID', 'Title', 'Description', 'FileURL', 'IssuedDate', 'Creator', 'TargetStation', 'Status', 'TotalTarget', 'TotalAck', 'AuditPDF_URL', 'Priority']`
2. **`Acknowledgment`**: `['IIBID', 'Title', 'UserEmail', 'UserName', 'Station', 'AckStatus', 'AckDate', 'LateStatus', 'LateReason', 'NotePDF_URL', 'ReconciledBy', 'ReconcileReason']`
3. **`Staff`**: `['Email', 'Name', 'Station', 'Role', 'Status', 'LastUpdated', 'Team', 'VDRStatus']`
4. **`Settings`**: `['SettingKey', 'SettingValue', 'Description', 'UpdatedAt', 'UpdatedBy']`
5. **`AdminActivityLog`**: `['Timestamp', 'ActorEmail', 'ActorRole', 'ActorStation', 'ActionType', 'TargetID', 'Details']`
6. **`ReconcileTracking`**: `['Timestamp', 'IIBID', 'Station', 'StaffEmail', 'StaffName', 'ActionType', 'ActorEmail', 'Reason', 'EvidenceURL']`
7. **`GHAPasswords`**: `['IIBID', 'Station', 'Password', 'CreatedAt', 'ExpiresAt', 'Status']`

---

## 4. Strict Business & UI Rules
- **`Home` Tab**: Personal Action Center showing **only** documents the logged-in user is personally required to acknowledge. Never flood Superadmin's `Home` with station-specific documents from other stations.
- **`Acknowledgement Records` Tab**: Compliance tracking, station breakdown, Audit PDF links, and 5-day SLA countdown. Superadmin sees all DOM stations with a station filter; Station Admin is locked to their own station.
- **Completed vs Overdue Badge**: Any document with `pct === 100` (all target staff acknowledged) must render a green `Completed` badge even after the 5-day SLA cutoff has passed. Reserve `OVERDUE` strictly for incomplete (`pct < 100`) documents past deadline.
- **DOM Stations Only**: Dynamically load `Type === 'DOM'` from External Master Sheet and strictly exclude `AAA`.
