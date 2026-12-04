# Core Backend GAS Services & Business Logic

This reference contains copy-ready implementations for all core Google Apps Script backend services.

---

## 1. `Constants.gs` — System Configuration & RBAC

```javascript
const CONFIG = {
  APP_TITLE: 'GS IIB Acknowledgement System',
  DB_SHEET_ID: 'REPLACE_WITH_DATABASE_SHEET_ID',
  EXTERNAL_STAFF_SHEET_ID: 'REPLACE_WITH_EXTERNAL_STAFF_SHEET_ID',
  EXTERNAL_STAFF_SHEET_NAME: 'GUEST SERVICE STAFF INFORMATION',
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

  SLA_DAYS: 5,        // Day 1 = Issue Day -> Cutoff is Day 5 @ 23:59:59 (IssuedDate + 4 days)
  CACHE_TTL: 21600    // 6 hours
};

const ROLES = {
  SUPERADMIN: 'Superadmin',
  ADMIN: 'Admin',
  STAFF: 'Staff',
  GHA: 'GHA'
};

const STATUS = {
  ACK: { PENDING: 'Pending', ACKNOWLEDGED: 'Acknowledged', RECONCILED: 'Reconciled' },
  LATE: { ON_TIME: 'On-Time', LATE: 'Late' },
  IIB: { ACTIVE: 'Active', COMPLETED: 'Completed', ARCHIVED: 'Archived' }
};

const DOM_STATIONS = [
  'DMK', 'HKT', 'CNX', 'KBV', 'UTH', 'HDY', 'UBP', 'URT', 'CEI',
  'NST', 'ROI', 'KKC', 'NAK', 'TST', 'PHS', 'LOE', 'NNT', 'PRH', 'BFV', 'BKK'
];
```

---

## 2. `Code.gs` — Routing, Database Provisioning & Startup Bundle

```javascript
function doGet(e) {
  const p = e && e.parameter ? e.parameter : {};

  // Standalone 1-Click Ack Route: ?ack=IIB-2026-001
  if (p.ack) {
    const t = HtmlService.createTemplateFromFile('Acknowledge');
    t.iibId = String(p.ack).trim();
    return t.evaluate()
      .setTitle('Acknowledge Bulletin | ' + CONFIG.APP_TITLE)
      .addMetaTag('viewport', 'width=device-width, initial-scale=1.0, viewport-fit=cover')
      .setXFrameOptionsMode(HtmlService.XFrameOptionsMode.ALLOWALL);
  }

  // Superadmin Settings Route: ?settings=1
  if (p.settings === '1') {
    const t = HtmlService.createTemplateFromFile('Settings');
    return t.evaluate()
      .setTitle('System Settings | ' + CONFIG.APP_TITLE)
      .setXFrameOptionsMode(HtmlService.XFrameOptionsMode.ALLOWALL);
  }

  // Main Single Page Application Portal
  const t = HtmlService.createTemplateFromFile('Index');
  t.CONFIG = CONFIG;
  return t.evaluate()
    .setTitle(CONFIG.APP_TITLE)
    .addMetaTag('viewport', 'width=device-width, initial-scale=1.0, viewport-fit=cover')
    .setXFrameOptionsMode(HtmlService.XFrameOptionsMode.ALLOWALL);
}

function include(filename) {
  return HtmlService.createHtmlOutputFromFile(filename).getContent();
}

/**
 * Single-Round-Trip Initial Bundle
 */
function getInitialPortalBundle() {
  try {
    const user = getRealUserInfo();
    const ss = SpreadsheetApp.openById(CONFIG.DB_SHEET_ID);

    // Fetch IIBs
    const iibSheet = ss.getSheetByName(CONFIG.SHEETS.IIB);
    const iibRows = iibSheet.getDataRange().getValues();
    const iibHeaders = iibRows[0];
    const iibs = iibRows.slice(1).map(r => {
      let obj = {};
      iibHeaders.forEach((h, i) => obj[h] = r[i]);
      return obj;
    }).filter(x => x.Status !== 'Archived');

    // Fetch User Relevant Acknowledgements
    const ackSheet = ss.getSheetByName(CONFIG.SHEETS.ACK);
    const ackRows = ackSheet.getDataRange().getValues();
    const ackHeaders = ackRows[0];
    const cols = getAckCols(ackHeaders);

    let acks = [];
    if (user.role === ROLES.SUPERADMIN) {
      acks = ackRows.slice(1).map(r => {
        let obj = {};
        ackHeaders.forEach((h, i) => obj[h] = r[i]);
        return obj;
      });
    } else if (user.role === ROLES.ADMIN) {
      acks = ackRows.slice(1).filter(r => String(r[cols.station]).toUpperCase() === user.station.toUpperCase()).map(r => {
        let obj = {};
        ackHeaders.forEach((h, i) => obj[h] = r[i]);
        return obj;
      });
    } else {
      acks = ackRows.slice(1).filter(r => String(r[cols.userEmail]).toLowerCase() === user.email.toLowerCase()).map(r => {
        let obj = {};
        ackHeaders.forEach((h, i) => obj[h] = r[i]);
        return obj;
      });
    }

    return {
      success: true,
      user: user,
      iibs: iibs,
      acks: acks
    };
  } catch (err) {
    return { success: false, message: err.message };
  }
}
```

---

## 3. `Auth.gs` — Zero-Trust Server-Side RBAC

```javascript
/**
 * Resolves current user email from active Google Session and matches role.
 * NEVER trust client-supplied email/role.
 */
function getRealUserInfo() {
  const email = Session.getActiveUser().getEmail().toLowerCase().trim();
  if (!email) {
    return { email: 'anonymous@guest.local', name: 'Anonymous Crew', role: ROLES.STAFF, station: 'DMK' };
  }

  const ss = SpreadsheetApp.openById(CONFIG.DB_SHEET_ID);
  const staffSheet = ss.getSheetByName(CONFIG.SHEETS.STAFF);
  const rows = staffSheet.getDataRange().getValues();

  for (let i = 1; i < rows.length; i++) {
    const rowEmail = String(rows[i][0]).toLowerCase().trim();
    if (rowEmail === email) {
      return {
        email: email,
        name: String(rows[i][1]).trim(),
        station: String(rows[i][2]).toUpperCase().trim() || 'DMK',
        role: String(rows[i][3]).trim() || ROLES.STAFF
      };
    }
  }

  // Fallback default for domain users not yet in Staff list
  return { email: email, name: email.split('@')[0], role: ROLES.STAFF, station: 'DMK' };
}

function requireSuperAdmin() {
  const u = getRealUserInfo();
  if (u.role !== ROLES.SUPERADMIN) {
    throw new Error('Access denied: Requires Superadmin privilege.');
  }
  return u;
}

function requireStationAdmin(station) {
  const u = getRealUserInfo();
  if (u.role === ROLES.SUPERADMIN) return u;
  if (u.role === ROLES.ADMIN && u.station.toUpperCase() === String(station).toUpperCase()) return u;
  throw new Error('Access denied: Scoped strictly to Station ' + u.station);
}

function getAckCols(headers) {
  return {
    iibId: headers.indexOf('IIBID'),
    title: headers.indexOf('Title'),
    userEmail: headers.indexOf('UserEmail'),
    userName: headers.indexOf('UserName'),
    station: headers.indexOf('Station'),
    ackStatus: headers.indexOf('AckStatus'),
    ackDate: headers.indexOf('AckDate'),
    lateStatus: headers.indexOf('LateStatus'),
    lateReason: headers.indexOf('LateReason'),
    notePdfUrl: headers.indexOf('NotePDF_URL'),
    reconciledBy: headers.indexOf('ReconciledBy'),
    reconcileReason: headers.indexOf('ReconcileReason')
  };
}
```

---

## 4. `AcknowledgeService.gs` — Two-Phase Sub-Second Acknowledgement

```javascript
/**
 * PHASE 1: Sub-Second Atomic Database Row Write (< 500ms)
 */
function apiAcknowledge(iibId, lateReason, stationOverride, ghaPasswordInput) {
  const lock = LockService.getScriptLock();
  lock.waitLock(10000); // 10s wait lock

  try {
    const user = getRealUserInfo();
    const ss = SpreadsheetApp.openById(CONFIG.DB_SHEET_ID);
    const ackSheet = ss.getSheetByName(CONFIG.SHEETS.ACK);
    const data = ackSheet.getDataRange().getValues();
    const cols = getAckCols(data[0]);

    // Locate target row
    let targetRowIdx = -1;
    for (let i = 1; i < data.length; i++) {
      if (String(data[i][cols.iibId]).trim() === String(iibId).trim() &&
          String(data[i][cols.userEmail]).toLowerCase().trim() === user.email) {
        targetRowIdx = i;
        break;
      }
    }

    if (targetRowIdx === -1) {
      throw new Error('No pending record found for this document and user.');
    }

    const row = data[targetRowIdx].slice();
    if (String(row[cols.ackStatus]).trim() === STATUS.ACK.ACKNOWLEDGED) {
      return { success: true, alreadyAck: true, iibId: iibId };
    }

    // SLA Cutoff Verification
    const now = new Date();
    const issuedDate = getIibIssuedDate_(ss, iibId);
    const lateStatus = calculateLateStatus(issuedDate, now);

    if (lateStatus === STATUS.LATE.LATE && (!lateReason || !String(lateReason).trim())) {
      throw new Error('Mandatory late reason is required after the 5-day SLA deadline.');
    }

    // Update row in memory
    row[cols.ackStatus] = STATUS.ACK.ACKNOWLEDGED;
    row[cols.ackDate] = now;
    row[cols.lateStatus] = lateStatus;
    row[cols.lateReason] = lateReason || '';

    // Atomic 1-row physical write
    ackSheet.getRange(targetRowIdx + 1, 1, 1, row.length).setValues([row]);
    SpreadsheetApp.flush();

    return {
      success: true,
      iibId: iibId,
      lateStatus: lateStatus
    };
  } finally {
    lock.releaseLock();
  }
}

/**
 * PHASE 2: Asynchronous Post-Acknowledgement Heavy Tasks
 * Called via client setTimeout(..., 50) so Phase 1 is never blocked by PDF generation.
 */
function apiPostAcknowledgeTasks(iibId, lateStatus, lateReason) {
  try {
    const user = getRealUserInfo();
    const ss = SpreadsheetApp.openById(CONFIG.DB_SHEET_ID);

    // 1. Generate Late Explanation PDF if acknowledged late
    if (lateStatus === STATUS.LATE.LATE) {
      generateLateNotePdf_(ss, iibId, user, lateReason);
    }

    // 2. Check if Station or Global ALL reached 100% completion -> Generate Audit PDF
    checkCompletionAndAudit(iibId);

    return { success: true };
  } catch (err) {
    console.error('Phase 2 background task error: ' + err.message);
    return { success: false, error: err.message };
  }
}
```

---

## 5. `SharedUtilsService.gs` — 5-Day SLA Cutoff Engine

```javascript
/**
 * 5-Day SLA Rule: Issue Day = Day 1; Cutoff is Day 5 @ 23:59:59 Asia/Bangkok
 */
function calculateLateStatus(issuedDateObj, ackDateObj) {
  if (!issuedDateObj) return STATUS.LATE.ON_TIME;
  const issued = new Date(issuedDateObj);
  const ack = ackDateObj ? new Date(ackDateObj) : new Date();

  // Deadline = Issued Date + 4 calendar days @ 23:59:59
  const deadline = new Date(issued.getFullYear(), issued.getMonth(), issued.getDate() + 4, 23, 59, 59, 999);
  return (ack.getTime() > deadline.getTime()) ? STATUS.LATE.LATE : STATUS.LATE.ON_TIME;
}

function getIibIssuedDate_(ss, iibId) {
  const iibSheet = ss.getSheetByName(CONFIG.SHEETS.IIB);
  const data = iibSheet.getDataRange().getValues();
  for (let i = 1; i < data.length; i++) {
    if (String(data[i][0]).trim() === String(iibId).trim()) {
      return data[i][4]; // IssuedDate column
    }
  }
  return new Date();
}
```

---

## 6. `ReminderService.gs` — 100% Individual Reminders with Deduplication

```javascript
/**
 * Daily 08:05 Trigger: Sends individual emails only to pending staff (never blasts the Mail Group).
 */
function processDailyReminders() {
  const ss = SpreadsheetApp.openById(CONFIG.DB_SHEET_ID);
  const ackSheet = ss.getSheetByName(CONFIG.SHEETS.ACK);
  const data = ackSheet.getDataRange().getValues();
  const cols = getAckCols(data[0]);

  const alreadySentToday = getAlreadySentReminderEmailsToday_();
  let sentCount = 0;

  for (let i = 1; i < data.length; i++) {
    const status = String(data[i][cols.ackStatus]).trim();
    if (status !== STATUS.ACK.PENDING) continue;

    const email = String(data[i][cols.userEmail]).toLowerCase().trim();
    if (!email || alreadySentToday.has(email)) continue;

    const iibId = data[i][cols.iibId];
    const title = data[i][cols.title];
    const staffName = data[i][cols.userName];

    sendIndividualReminderEmail_(email, staffName, iibId, title);
    alreadySentToday.add(email);
    sentCount++;
  }

  saveAlreadySentReminderEmailsToday_(alreadySentToday);
  console.log(`Sent ${sentCount} individual reminder emails.`);
}

function getAlreadySentReminderEmailsToday_() {
  const todayKey = 'REMINDER_SENT_' + Utilities.formatDate(new Date(), 'Asia/Bangkok', 'yyyy-MM-dd');
  const cache = CacheService.getScriptCache().get(todayKey);
  if (cache) {
    return new Set(JSON.parse(cache));
  }
  return new Set();
}

function saveAlreadySentReminderEmailsToday_(setObj) {
  const todayKey = 'REMINDER_SENT_' + Utilities.formatDate(new Date(), 'Asia/Bangkok', 'yyyy-MM-dd');
  CacheService.getScriptCache().put(todayKey, JSON.stringify(Array.from(setObj)), 86400);
}
```
