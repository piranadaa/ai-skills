---
name: gas-enterprise-ack-app
description: Blueprint and modular 23-file architecture for building or cloning enterprise Google Apps Script (GAS) document distribution, acknowledgement, SLA compliance tracking, and multi-station audit web apps backed by Google Sheets. Use when creating a new acknowledgement/bulletin/policy/SOP app in the style of the AirAsia GS IIB System, scaling a GAS + Sheets app nationwide, or adding features to an existing acknowledgement app.
---

# Enterprise GAS Acknowledgement & Audit Web App Blueprint

Architecture and execution blueprint for cloning or building a production-grade Document Distribution, Acknowledgement, SLA Compliance, and Audit System on **Google Apps Script (GAS) + Google Sheets + Google Drive**.

For copy-ready code patterns (`Constants.gs`, Two-Phase Fast Acknowledge, Email Reply ACK with 6-Digit PIN, Daily Reminder Queue + Deduplication, and Liquid Glass Dropdown Engine), read [`references/code-templates.md`](references/code-templates.md).

For complete HTML templates (`Index.html`, `Acknowledge.html`), Liquid Glass CSS tokens, frontend SPA engine, and step-by-step cloning instructions, activate or refer to the **`iib-app-builder`** skill.

---

## 1. 23-File Modular File Structure (Clasp-Ready)

Split backend and frontend responsibilities into focused files rather than a single monolithic `Code.gs`:

### Backend (`.gs` — 16 Files)
1. **`Constants.gs`**: `CONFIG` (Database Sheet ID, External Master Sheet ID, Drive Folder IDs, Mail Group, SLA days), `STATUS`, `ROLES`, `GLOBAL_KNOWN_ALIASES`, column header maps, and cache keys.
2. **`Code.gs`**: `doGet(e)` router (`?ack=<ID>`, `?settings=1`, or main portal), `include()`, `autoInitializeDatabase()`, `cleanDatabaseSheet()` (safe deduplication + orphan cleanup), and `getInitialPortalBundle()` (single-RPC startup payload).
3. **`Auth.gs`**: Zero-trust server-side RBAC (`getRealUserInfo()`, `requireSuperAdmin()`, `requireStationAdmin(station)`), and dynamic header index lookup (`getAckCols(headers)`).
4. **`SharedUtilsService.gs`**: ID normalization (`normalizeIibId`, `matchIibId`), 5-day SLA cutoff & late calculation (`resolveIibIssuedCutoff_`, `calculateLateStatus`), staff identity matching (`areSameStaffIdentityByName_`), and safe email dispatch (`safeSendEmail_` with daily quota guard and retry queue).
5. **`AcknowledgeService.gs`**:
   - **Phase 1 (`apiAcknowledge`)**: Sub-second `LockService` critical section that updates only the target row (`sheet.getRange(rowIdx, 1, 1, width).setValues([rowValues])`), updates `CacheService` optimistically, and returns immediately.
   - **Phase 2 (`apiPostAcknowledgeTasks`)**: Triggered asynchronously via `setTimeout(..., 50)` from the client after Phase 1 succeeds; handles heavy Late Explanation PDF creation and Station/ALL Audit PDF completion checks without blocking the user UI.
   - **Admin Reconciliation**: `apiManualReconcile` (single staff with PDF evidence + reason) and `apiBulkReconcileStation` (bulk station clearance).
6. **`IibService.gs`**: Document/bulletin creation (`processIIBForm`), Base64 Drive upload, edit, delete, and target station fan-out.
7. **`EmailService.gs`**: Hybrid initial broadcast:
   - When `TargetStation === 'ALL'`: sends 1 broadcast email to the central Mail Group (`CONFIG.IIB_DISTRIBUTION_GROUP_EMAIL`) plus individual direct emails to `Admin` and `GHA` staff.
   - When station-specific: sends individual direct emails to targeted station staff.
   - Attaches the PDF directly and embeds a pre-filled `mailto:` quick-acknowledge button for `No VDR` GHA staff.
8. **`ReminderService.gs`**:
   - `setupReminderTriggers()`: Daily 08:05 trigger for `processDailyReminders` + 10-minute trigger for `processIncomingEmailReplyAcks`.
   - `processDailyReminders()`: Sends **100% individual direct emails** to staff who still have `Pending` items (never blasts the Mail Group on reminders). Deduplicates recipients via `getAlreadySentReminderEmailsToday_()` (`CacheService` + `PropertiesService` + Gmail Sent scan) and resumes cleanly across GAS 6-minute limits via `IIB_DAILY_REMINDER_QUEUE_V3`.
   - Sends a `Due Tomorrow (Day 4 of 5)` escalation summary to Station Admins.
9. **`GhaPasswordService.gs`**: Generates and rotates a 6-digit PIN per `(DocID, Station)` stored in the `GHAPasswords` sheet (`getOrCreateGhaAckPin`), processes incoming `IIB-ACK | <ID> | <Email> | <6-digit PIN>` email replies (`processIncomingEmailReplyAcks`), and cleans up expired PINs (`cleanupUnusedGhaPasswords_`).
10. **`AuditPdfService.gs`**: Generates immutable Station Audit PDFs and Master ALL-Stations Audit PDFs (`checkCompletionAndAudit`, `generateStationAuditPDF`), supports Superadmin date override (`apiOverrideAckDate`), logs manual interventions to `ReconcileTracking`, and serves cached 12-month station intervention rankings (`apiGetAnnualReconcileStats`).
11. **`StaffService.gs`**: Merges External Master Staff Sheet (`Type === 'DOM'`, excluding `AAA` and `Pending`/`Resigned`) with the local `Staff` sheet (`getMergedStaffData`), enforces Email-first identity with Name fallback, deduplicates multi-base staff (preferring `DMK`), and migrates pending rows on station transfer (`syncAckRecordsOnStationChange_`).
12. **`DashboardService.gs`**: Converts `IIBUpdate` and `Acknowledgment` sheets into compact 2D array payloads (`Idx` schema) with `CacheService` acceleration (`getCompactDashboardData`).
13. **`ArchiveService.gs`**: Monthly trigger (`checkAndRunScheduledBackupAndArchive`) that archives completed documents older than 3 months into a separate Archive Spreadsheet while keeping seamless read access via `getCombinedSheetRowsWithArchive_()`.
14. **`AdminActivityService.gs`**: 30-day rolling security audit trail (`logAdminActivity`, `purgeOldAdminActivityLogs`).
15. **`SettingsService.gs`**: Runtime key-value configuration backed by the `Settings` sheet (`getAppSettings`, `saveAppSettings`).
16. **`Tests.gs`**: Built-in unit and integration test runner (`runSystemUnitTests`, `runScheduledSystemUnitTests`).

### Frontend (`.html` — 6 Files)
1. **`Index.html`**: Main SPA shell (`Home`, `All Announcements`, `Acknowledgement Records`, `Staff Directory`, `System Guide`, and Admin Modals).
2. **`Acknowledge.html`**: Standalone 1-click acknowledgement landing view (`?ack=<ID>`) with embedded PDF preview, GHA PIN input, and late-reason form.
3. **`Settings.html`**: Superadmin configuration view (`?settings=1`).
4. **`JavaScript.html`**: Client state machine, shared O(1) index (`getUnifiedStatsSharedIndex_`) for `getUnifiedIIBStats`, optimistic UI updates, Admin 5-day SLA live countdown timer (`buildAdminTableCountdownHtml`), and custom Liquid Glass dropdown engine (`initLiquidGlassDropdowns`).
5. **`Stylesheet.html`**: AirAsia Red (`#E11D48`) & Slate corporate theme, Liquid Glass translucent surfaces (`backdrop-filter: blur(22px) saturate(190%)`), and responsive layout rules.
6. **`SharedUtils.html`**: Isomorphic ID/station/date normalization helpers shared between views.

---

## 2. Database Schema (7 Google Sheets Tabs)

Auto-initialize these 7 tabs via `autoInitializeDatabase()` in `Code.gs`:

1. **`IIBUpdate`** *(Document Master)*:
   `['IIBID', 'Title', 'Description', 'FileURL', 'IssuedDate', 'Creator', 'TargetStation', 'Status', 'TotalTarget', 'TotalAck', 'AuditPDF_URL', 'Priority']`
2. **`Acknowledgment`** *(Per-Staff Audit Log)*:
   `['IIBID', 'Title', 'UserEmail', 'UserName', 'Station', 'AckStatus', 'AckDate', 'LateStatus', 'LateReason', 'NotePDF_URL', 'ReconciledBy', 'ReconcileReason']`
3. **`Staff`** *(Local Staff & Role Overrides)*:
   `['Email', 'Name', 'Station', 'Role', 'Status', 'LastUpdated', 'Team', 'VDRStatus']`
4. **`Settings`** *(Runtime Config)*:
   `['SettingKey', 'SettingValue', 'Description', 'UpdatedAt', 'UpdatedBy']`
5. **`AdminActivityLog`** *(30-Day Rolling Audit)*:
   `['Timestamp', 'ActorEmail', 'ActorRole', 'ActorStation', 'ActionType', 'TargetID', 'Details']`
6. **`ReconcileTracking`** *(12-Month Intervention Leaderboard)*:
   `['Timestamp', 'IIBID', 'Station', 'StaffEmail', 'StaffName', 'ActionType', 'ActorEmail', 'Reason', 'EvidenceURL']`
7. **`GHAPasswords`** *(6-Digit PINs per Document + Station)*:
   `['IIBID', 'Station', 'Password', 'CreatedAt', 'ExpiresAt', 'Status']`

---

## 3. Core Engineering Invariants

1. **Zero-Trust RBAC**: Always resolve the caller on the server via `Session.getActiveUser().getEmail()` inside `getRealUserInfo()`. Never trust client-supplied role or email parameters for write mutations.
2. **Two-Phase Fast Acknowledge**: Keep `apiAcknowledge` under 500ms by writing only the single matched row and deferring all PDF generation (`apiPostAcknowledgeTasks`) to an async secondary call.
3. **5-Day SLA Cutoff**: Issue Day = Day 1; deadline is `23:59:59` on Day 5 (`IssuedDate + 4 calendar days`). Past cutoff requires a mandatory `LateReason` (or GHA PIN validation) and generates a Late Explanation PDF.
4. **Completed Status Consistency**: Once `pct === 100` (all target staff acknowledged), render a green `Completed` badge even if the 5-day SLA window has elapsed; reserve `OVERDUE` strictly for incomplete (`pct < 100`) documents past deadline.
5. **100% Individual Auto-Reminders with Deduplication**: Daily reminders must only email individual staff with pending documents—never the Mail Group—and must record sent addresses via `getAlreadySentReminderEmailsToday_()` so re-runs on the same day never send duplicate emails.
6. **Safe Database Cleanup (`cleanDatabaseSheet`)**: Deduplicating `Acknowledgment` rows must keep the most complete row (`AckStatus === 'Acknowledged'` over `'Pending'`), never delete valid pending tasks for active `IIBUpdate` records, and preserve multi-station keys `(Email + Station)` in `Staff`.

---

## 4. Step-by-Step Workflow to Clone for a New Document Type

When asked to build a new app in this style (e.g., SOP, Safety Notice, Policy, Training Bulletin):

1. **Configure Identity & Constants (`Constants.gs`)**:
   - Rename the document prefix (e.g., `IIB` $\rightarrow$ `SOP` or `POL`) and update `CONFIG.APP_TITLE`, `CONFIG.DB_SHEET_ID`, `CONFIG.EXTERNAL_STAFF_SHEET_ID`, and Drive folder IDs (`DOCS`, `LATE_NOTES`, `AUDIT_REPORTS`).
2. **Provision Database (`Code.gs`)**:
   - Run `autoInitializeDatabase()` once from the GAS editor to create all 7 sheets with bold headers and frozen top rows.
3. **Verify Staff & Station Sync (`StaffService.gs`)**:
   - Confirm External Master Sheet column mappings (`Email`, `Name`, `Station`, `Type === 'DOM'`, `VDRStatus`), ensuring dummy station `AAA` is excluded.
4. **Customize UI Labels & Branding (`Index.html`, `Stylesheet.html`)**:
   - Keep the navigation structure (`Home` for personal pending items only, `Acknowledgement Records` for station/global compliance tracking) and Liquid Glass dropdown system (`initLiquidGlassDropdowns`).
5. **Enable Background Triggers (`ReminderService.gs`, `ArchiveService.gs`)**:
   - Run `setupReminderTriggers()` to register the daily 08:05 reminder trigger and 10-minute email-reply ACK scanner.
6. **Verify with Unit Tests (`Tests.gs`)**:
   - Execute `runSystemUnitTests()` in the GAS IDE and confirm 100% pass rate before deploying as a Web App (`Execute as: Me`, `Who has access: Anyone within organization`).
