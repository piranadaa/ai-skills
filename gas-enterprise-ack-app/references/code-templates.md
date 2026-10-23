# Core Code Templates for GAS Enterprise Acknowledgement Apps

Copy-ready patterns extracted from the production 23-file modular AirAsia GS Acknowledgement architecture.

---

## 1. `Constants.gs` — Global Config, RBAC Roles & Cache Keys

```javascript
const CONFIG = {
  APP_TITLE: 'Enterprise Document Acknowledgement System',
  DB_SHEET_ID: 'REPLACE_WITH_GOOGLE_SHEET_ID',
  EXTERNAL_STAFF_SHEET_ID: 'REPLACE_WITH_MASTER_STAFF_SHEET_ID',
  EXTERNAL_STAFF_SHEET_NAME: 'StaffList',
  IIB_DISTRIBUTION_GROUP_EMAIL: 'distribution_group@company.com',

  FOLDERS: {
    DOCS: 'REPLACE_WITH_DOCS_FOLDER_ID',
    LATE_NOTES: 'REPLACE_WITH_LATE_NOTES_FOLDER_ID',
    AUDIT_REPORTS: 'REPLACE_WITH_AUDIT_FOLDER_ID'
  },

  SHEETS: {
    IIB: 'IIBUpdate',
    ACK: 'Acknowledgment',
    STAFF: 'Staff',
    SETTINGS: 'Settings',
    ADMIN_LOG: 'AdminActivityLog',
    RECONCILE_TRACKING: 'ReconcileTracking',
    GHA_PASSWORDS: 'GHAPasswords'
  },

  SLA_DAYS: 5,       // Issue Day = Day 1 -> Cutoff is end of Day 5 (IssuedDate + 4 calendar days)
  CACHE_TTL: 21600   // 6 hours
};

const ROLES = {
  SUPERADMIN: 'Superadmin',
  ADMIN: 'Admin',
  STAFF: 'Staff',
  GHA: 'GHA'
};

const STATUS = {
  ACK: { PENDING: 'Pending', ACKNOWLEDGED: 'Acknowledged' },
  LATE: { ON_TIME: 'On-Time', LATE: 'Late' },
  IIB: { ACTIVE: 'Active', COMPLETED: 'Completed', ARCHIVED: 'Archived' }
};
```

---

## 2. `AcknowledgeService.gs` — Two-Phase Sub-Second Acknowledgement

Split acknowledgement into a fast row write (`apiAcknowledge`) and an asynchronous post-processing call (`apiPostAcknowledgeTasks`) so users get instant UI confirmation without waiting for PDF generation.

```javascript
/**
 * PHASE 1: Instant DB write (< 500ms)
 */
function apiAcknowledge(iibId, lateReason, stationOverride, ghaPasswordInput) {
  const lock = LockService.getScriptLock();
  lock.waitLock(10000);
  try {
    const user = getRealUserInfo();
    const ss = getDatabaseSpreadsheet_();
    const ackSheet = ss.getSheetByName(CONFIG.SHEETS.ACK);
    const data = ackSheet.getDataRange().getValues();
    const cols = getAckCols(data[0]);

    const targetRowIdx = findUserAckRowIndex_(data, cols, iibId, user);
    if (targetRowIdx === -1) throw new Error('Acknowledgement record not found.');

    const row = data[targetRowIdx].slice();
    if (String(row[cols.ackStatus]).trim() === STATUS.ACK.ACKNOWLEDGED) {
      return { success: true, alreadyAck: true, iibId: iibId };
    }

    // Validate 6-digit PIN if user is GHA
    const station = String(row[cols.station] || user.station || '').trim().toUpperCase();
    if (String(user.role).toUpperCase() === 'GHA') {
      const pinCheck = verifyGhaAckPin(iibId, station, ghaPasswordInput);
      if (!pinCheck.valid) throw new Error(pinCheck.message || 'Invalid 6-digit GHA Password.');
    }

    const now = new Date();
    const issuedDate = getIibIssuedDateFast_(ss, iibId);
    const lateStatus = calculateLateStatus(issuedDate, now);
    if (lateStatus === STATUS.LATE.LATE && (!lateReason || !String(lateReason).trim())) {
      throw new Error('Late reason is required after the 5-day SLA window.');
    }

    row[cols.ackStatus] = STATUS.ACK.ACKNOWLEDGED;
    row[cols.ackDate] = now;
    row[cols.lateStatus] = lateStatus;
    row[cols.lateReason] = lateReason || '';

    // Single-row write (1-indexed)
    ackSheet.getRange(targetRowIdx + 1, 1, 1, row.length).setValues([row]);
    SpreadsheetApp.flush();

    return {
      success: true,
      iibId: iibId,
      station: station,
      ackDate: now.toISOString(),
      lateStatus: lateStatus,
      needsPostTask: true
    };
  } finally {
    lock.releaseLock();
  }
}

/**
 * PHASE 2: Heavy PDF generation & Station Audit check (invoked via setTimeout on client)
 */
function apiPostAcknowledgeTasks(iibId, station, lateReason) {
  const user = getRealUserInfo();
  if (lateReason) {
    generateLateNotePDF(iibId, user.email, user.name, station, lateReason, new Date());
  }
  checkCompletionAndAudit(iibId, station);
  return { success: true };
}
```

---

## 3. `ReminderService.gs` — 100% Individual Reminders with Same-Day Deduplication & Timeout Queue

Never blast the Mail Group on daily reminders. Track every recipient sent today across `CacheService`, `PropertiesService`, and Gmail Sent folder, and checkpoint progress at 4.5 minutes.

```javascript
function processDailyReminders() {
  const lock = LockService.getScriptLock();
  if (!lock.tryLock(5000)) return;

  const startTime = Date.now();
  const MAX_EXECUTION_MS = 270000; // 4.5 minutes safety cutoff
  const alreadySentToday = getAlreadySentReminderEmailsToday_();

  try {
    const pendingByEmail = buildPendingTasksByRecipient_(); // Groups active pending items per individual email
    const recipients = Object.keys(pendingByEmail);

    for (let i = 0; i < recipients.length; i++) {
      if (Date.now() - startTime > MAX_EXECUTION_MS) {
        scheduleReminderContinuationTrigger_();
        break;
      }
      const email = recipients[i].toLowerCase().trim();
      if (alreadySentToday[email]) continue;

      const sentOk = sendIndividualPendingDigestEmail_(email, pendingByEmail[email]);
      if (sentOk) {
        recordSentReminderEmailToday_(email, alreadySentToday);
      }
    }
  } finally {
    lock.releaseLock();
  }
}
```

---

## 4. `GhaPasswordService.gs` — 6-Digit PIN & Email Reply Auto-Acknowledge (`No VDR`)

Allows GHA staff without Google Workspace accounts (`No VDR`) to acknowledge directly by replying to the notification email with their station's 6-digit PIN.

```javascript
/**
 * Runs every 10 minutes via time-driven trigger.
 * Matches subject/body pattern: IIB-ACK | <IIBID> | <StaffEmail> | <6-digit PIN>
 */
function processIncomingEmailReplyAcks() {
  const threads = GmailApp.search('subject:"IIB-ACK" newer_than:2d', 0, 30);
  threads.forEach(thread => {
    const messages = thread.getMessages();
    messages.forEach(msg => {
      if (msg.isStarred()) return;
      const combined = msg.getSubject() + '\n' + msg.getPlainBody();
      const match = combined.match(/IIB-ACK\s*\|\s*([^|\r\n]+)\s*\|\s*([^|\r\n]+)\s*\|\s*(\d{6})/i);
      if (!match) return;

      const iibId = normalizeIibId(match[1]);
      const staffEmail = String(match[2]).trim().toLowerCase();
      const pin = String(match[3]).trim();

      const res = acknowledgeViaEmailReply_(iibId, staffEmail, pin);
      if (res.success) msg.star();
    });
  });
}
```

---

## 5. `JavaScript.html` — Completed vs Overdue SLA Badge & Liquid Glass Dropdowns

Ensure documents that reach `100%` acknowledgement always display a green `Completed` badge even after the 5-day SLA window has passed.

```javascript
function resolveDocumentLifecycleBadge(stats, isOverdueWindow) {
  const isCompleted = stats.pct === 100 || String(stats.status).toLowerCase() === 'completed';
  if (isCompleted) {
    return { label: 'Completed', cssClass: 'bg-emerald-50 text-emerald-700 border-emerald-200' };
  }
  if (isOverdueWindow) {
    return { label: 'OVERDUE', cssClass: 'bg-rose-50 text-rose-700 border-rose-200 animate-pulse' };
  }
  return { label: 'Active', cssClass: 'bg-amber-50 text-amber-700 border-amber-200' };
}
```
