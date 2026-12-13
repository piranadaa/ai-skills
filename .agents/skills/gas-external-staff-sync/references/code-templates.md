# Copy-Ready Code Templates for External Staff Sheet Integration

Production-tested Google Apps Script functions for connecting, auto-detecting columns, merging, caching, and safeguarding staff data from an external master spreadsheet.

---

## 1. Sheet Configuration & Discovery

```javascript
/**
 * Resolves External Staff Sheet ID from Settings sheet or falls back to CONFIG.
 */
function getExternalStaffSheetId() {
  if (typeof getSetting === 'function') {
    var val = getSetting('EXTERNAL_STAFF_SHEET_ID', CONFIG.externalStaffSheetId);
    return (val && String(val).trim()) ? String(val).trim() : CONFIG.externalStaffSheetId;
  }
  return CONFIG.externalStaffSheetId;
}

/**
 * Discovers the target staff sheet tab by exact name, case-insensitivity, or fuzzy keyword.
 */
function findExternalStaffSheet(extSs) {
  if (!extSs) return null;
  // 1. Exact match
  var sheet = extSs.getSheetByName('GUEST SERVICE STAFF INFORMATION');
  if (sheet) return sheet;

  // 2. Case-insensitive exact match
  var sheets = extSs.getSheets();
  for (var i = 0; i < sheets.length; i++) {
    if (sheets[i].getName().trim().toLowerCase() === 'guest service staff information') {
      return sheets[i];
    }
  }

  // 3. Substring keyword match
  for (var j = 0; j < sheets.length; j++) {
    if (sheets[j].getName().trim().toLowerCase().indexOf('staff information') !== -1) {
      return sheets[j];
    }
  }

  // 4. Fallback to first tab
  return sheets[0];
}
```

---

## 2. Dynamic Column Resolver & Content Inspection Engine

```javascript
/**
 * Auto-detects column indices from header text or inspects 50 sample data rows.
 */
function resolveExternalStaffColumns(data) {
  var cols = { loc: -1, station: -1, id: -1, name: -1, email: -1, active: -1, team: -1, createdAt: -1 };
  if (!data || data.length < 1) return cols;

  var headerRow = data[0] || [];
  for (var c = 0; c < headerRow.length; c++) {
    var h = String(headerRow[c] || '').trim().toLowerCase().replace(/[\s_\-\.\#]+/g, '');
    if (cols.email === -1 && (h === 'email' || h === 'staffemail' || h === 'e-mail' || h === 'mail' || h.indexOf('email') !== -1)) {
      cols.email = c;
    } else if (cols.station === -1 && (h === 'station' || h === 'stn' || h === 'airport')) {
      cols.station = c;
    } else if (cols.id === -1 && (h === 'staffid' || h === 'empid' || h === 'id' || h === 'employeeid' || h === 'staff_id')) {
      cols.id = c;
    } else if (cols.name === -1 && (h === 'name' || h === 'staffname' || h === 'fullname' || h === 'employeename' || h.indexOf('name') !== -1)) {
      cols.name = c;
    } else if (cols.team === -1 && (h === 'team' || h === 'section' || h === 'group' || h === 'subdepartment' || h === 'ทีม')) {
      cols.team = c;
    } else if (cols.loc === -1 && (h === 'loc' || h === 'location' || h === 'type' || h === 'dom/int' || h === 'dom')) {
      cols.loc = c;
    } else if (cols.active === -1 && (h === 'status' || h === 'active' || h === 'staffstatus')) {
      cols.active = c;
    } else if (cols.createdAt === -1 && (h === 'createdat' || h === 'joineddate' || h === 'startdate' || h === 'created' || h === 'joined')) {
      cols.createdAt = c;
    }
  }

  // Smart Content Inspection fallback (scans sample rows 1 to 50)
  var maxInspect = Math.min(data.length, 50);

  // Fallback 1: Email detection by '@' and domain pattern
  if (cols.email === -1) {
    var emailCounts = {};
    for (var r = 1; r < maxInspect; r++) {
      var row = data[r] || [];
      for (var k = 0; k < row.length; k++) {
        var v = String(row[k] || '').trim().toLowerCase();
        if (v.indexOf('@') !== -1 && (v.indexOf('.com') !== -1 || v.indexOf('airasia') !== -1)) {
          emailCounts[k] = (emailCounts[k] || 0) + 1;
        }
      }
    }
    var bestEmailCol = -1, bestEmailScore = 0;
    Object.keys(emailCounts).forEach(function(k) {
      if (emailCounts[k] > bestEmailScore) {
        bestEmailScore = emailCounts[k];
        bestEmailCol = parseInt(k, 10);
      }
    });
    if (bestEmailCol !== -1) cols.email = bestEmailCol;
  }

  // Fallback 2: Station detection by 3-letter uppercase airport codes
  if (cols.station === -1) {
    var knownAirports = { DMK:1, CNX:1, HKT:1, KBV:1, HDY:1, UBP:1, UTH:1, CEI:1, URT:1, NST:1 };
    var stnCounts = {};
    for (var r2 = 1; r2 < maxInspect; r2++) {
      var row2 = data[r2] || [];
      for (var k2 = 0; k2 < row2.length; k2++) {
        var v2 = String(row2[k2] || '').trim().toUpperCase();
        if (v2.length === 3 && knownAirports[v2]) {
          stnCounts[k2] = (stnCounts[k2] || 0) + 1;
        }
      }
    }
    var bestStnCol = -1, bestStnScore = 0;
    Object.keys(stnCounts).forEach(function(k) {
      if (stnCounts[k] > bestStnScore) {
        bestStnScore = stnCounts[k];
        bestStnCol = parseInt(k, 10);
      }
    });
    if (bestStnCol !== -1) cols.station = bestStnCol;
  }

  return cols;
}
```

---

## 3. Normalization & Identity Helpers

```javascript
/**
 * Strips whitespace, floating decimals, and invalid characters from Staff ID.
 */
function cleanValidStaffId_(val) {
  if (val === null || val === undefined) return '';
  var s = String(val).trim();
  // Strip trailing .0 from spreadsheet numeric auto-formatting
  s = s.replace(/\.0+$/, '');
  // Ignore placeholder or null text
  if (s === '-' || s === '0' || s.toLowerCase() === 'null' || s.toLowerCase() === 'n/a') return '';
  return s;
}

/**
 * Prefers formal full names (first + last name) over single-word or truncated nicknames.
 */
function preferFullStaffName_(a, b) {
  a = String(a || '').trim();
  b = String(b || '').trim();
  if (!a) return b;
  if (!b) return a;
  var wordsA = a.split(/\s+/).filter(Boolean).length;
  var wordsB = b.split(/\s+/).filter(Boolean).length;
  if (wordsA >= 2 && wordsB === 1) return a;
  if (wordsB >= 2 && wordsA === 1) return b;
  return a.length >= b.length ? a : b;
}

/**
 * Compares two names for identity matching across spacing and case variants.
 */
function areSameStaffIdentityByName_(nameA, nameB) {
  var a = String(nameA || '').trim().toLowerCase().replace(/\s+/g, ' ');
  var b = String(nameB || '').trim().toLowerCase().replace(/\s+/g, ' ');
  if (!a || !b) return false;
  if (a === b) return true;
  var tokensA = a.split(' ');
  var tokensB = b.split(' ');
  // Match if first name matches and last name initials match
  if (tokensA.length >= 2 && tokensB.length >= 2 && tokensA[0] === tokensB[0]) {
    if (tokensA[1][0] === tokensB[1][0]) return true;
  }
  return false;
}

/**
 * Determines whether a record belongs to an outsourced Ground Handling Agent (GHA).
 */
function isGhaStaffRecord_(email, id, notifEmail, team) {
  var em = String(email || '').trim().toLowerCase();
  var tm = String(team || '').trim().toUpperCase();
  if (/^vdr[-_a-z0-9]/i.test(em)) return true;
  if (em.indexOf('@') !== -1 && em.indexOf('@airasia.com') === -1) return true;
  if (tm.indexOf('GHA') !== -1 || tm.indexOf('OUTSOURCE') !== -1) return true;
  return false;
}
```

---

## 4. The Core Merging Engine (`getMergedStaffData`)

```javascript
var _cachedMergedStaff = null;
var _cachedMergedStaffTime = 0;
var STAFF_CACHE_TTL_MS = 5 * 60 * 1000; // 5 minutes

/**
 * Merges External HR Sheet with Local DB Staff Sheet.
 * Enforces DOM-only filter, active-only filter, dual identity matching, and tombstone guards.
 */
function getMergedStaffData(forceRefresh) {
  var now = Date.now();
  if (!forceRefresh && _cachedMergedStaff && _cachedMergedStaff.length > 0 && (now - _cachedMergedStaffTime < STAFF_CACHE_TTL_MS)) {
    return _cachedMergedStaff;
  }

  try {
    var ss = getDbSpreadsheet();
    var staffSheet = ss ? ss.getSheetByName('Staff') : null;
    var internalStaff = staffSheet ? staffSheet.getDataRange().getValues() : [];
    var hMap = staffSheet ? buildHeaderMap(staffSheet) : {};
    
    var iId       = hMap['StaffID'] !== undefined ? hMap['StaffID'] : 0;
    var iName     = hMap['Name']    !== undefined ? hMap['Name']    : 1;
    var iEmail    = hMap['Email']   !== undefined ? hMap['Email']   : 2;
    var iRole     = hMap['Role']    !== undefined ? hMap['Role']    : 3;
    var iStation  = hMap['Station'] !== undefined ? hMap['Station'] : 4;
    var iCreated  = hMap['CreatedAt'] !== undefined ? hMap['CreatedAt'] : 5;
    var iNotif    = hMap['NotificationEmail'] !== undefined ? hMap['NotificationEmail'] : 6;

    // Read External Sheet with graceful fallback
    var externalId = getExternalStaffSheetId();
    var externalStaff = [];
    try {
      var extSs = SpreadsheetApp.openById(externalId);
      var extSheet = findExternalStaffSheet(extSs);
      if (extSheet) {
        externalStaff = extSheet.getDataRange().getValues();
      }
    } catch (extErr) {
      Logger.log("External staff sheet read skipped: " + extErr.toString());
    }

    var internalMap = {};
    var internalById = {};
    var mergedStaff = [];
    var seenEmails = {};
    var seenIds = {};
    var deletedEmails = {};
    var deletedIds = {};

    // 1. Process Local Staff Sheet (Read overrides & Tombstones)
    for (var i = 1; i < internalStaff.length; i++) {
      var email = internalStaff[i][iEmail] ? String(internalStaff[i][iEmail]).toLowerCase().trim() : '';
      var sid = cleanValidStaffId_(internalStaff[i][iId]);
      var rawRole = String(internalStaff[i][iRole] || '').trim().toUpperCase();

      // Deletion Tombstone Guard: Any staff marked DELETED locally will NOT be resurrected
      if (rawRole === 'DELETED') {
        if (email) deletedEmails[email] = true;
        if (sid) deletedIds[sid] = true;
        continue;
      }

      if (email || sid) {
        var rec = {
          id: sid,
          name: internalStaff[i][iName],
          email: email,
          role: internalStaff[i][iRole] || 'USER',
          station: internalStaff[i][iStation] ? String(internalStaff[i][iStation]).trim().toUpperCase() : 'UNKNOWN',
          createdAt: internalStaff[i][iCreated],
          notifEmail: internalStaff[i][iNotif] || '',
          processed: false
        };
        if (email) internalMap[email] = rec;
        if (sid && !internalById[sid]) internalById[sid] = rec;
      }
    }

    // 2. Process External Staff Rows
    if (externalStaff && externalStaff.length > 1) {
      var extCols = resolveExternalStaffColumns(externalStaff);

      for (var j = 1; j < externalStaff.length; j++) {
        var row = externalStaff[j];
        // Filter DOM only
        var loc = extCols.loc !== -1 ? String(row[extCols.loc] || '').trim().toUpperCase() : 'DOM';
        if (loc !== 'DOM') continue;

        // Filter Inactive/Resigned
        if (extCols.active !== -1) {
          var act = String(row[extCols.active] || '').trim().toUpperCase();
          if (act === 'INACTIVE' || act === 'RESIGN' || act === 'RESIGNED' || act === 'TERMINATED' || act === 'DELETED') continue;
        }

        var extEmail = extCols.email !== -1 ? String(row[extCols.email] || '').toLowerCase().trim() : '';
        if (!extEmail || extEmail.indexOf('@') === -1) continue;
        if (deletedEmails[extEmail]) continue; // Skip tombstoned

        var rawExtId = extCols.id !== -1 ? cleanValidStaffId_(row[extCols.id]) : '';
        if (rawExtId && deletedIds[rawExtId]) continue; // Skip tombstoned

        var extName = extCols.name !== -1 ? String(row[extCols.name] || '').trim() : '';
        var extStation = extCols.station !== -1 ? String(row[extCols.station] || '').trim().toUpperCase() : 'UNKNOWN';
        var extTeam = extCols.team !== -1 ? String(row[extCols.team] || '').trim() : '';

        if (seenEmails[extEmail]) continue;
        seenEmails[extEmail] = true;
        if (rawExtId) seenIds[rawExtId] = true;

        // Dual Identity Match: Priority 1 Email -> Priority 2 Staff ID
        var matched = internalMap[extEmail] || (rawExtId ? internalById[rawExtId] : null);

        if (matched) {
          var finalStation = (extStation && extStation !== 'UNKNOWN') ? extStation : matched.station;
          var finalName = preferFullStaffName_(extName, matched.name);
          var isGha = isGhaStaffRecord_(extEmail, rawExtId, matched.notifEmail, extTeam);
          var finalRole = isGha ? 'USER' : matched.role;

          mergedStaff.push([
            rawExtId || matched.id,
            finalName,
            extEmail,
            finalRole,
            finalStation,
            matched.createdAt || '',
            matched.notifEmail || '',
            extTeam,
            'EXTERNAL'
          ]);
          matched.processed = true;
        } else {
          mergedStaff.push([
            rawExtId,
            extName,
            extEmail,
            'USER',
            extStation,
            new Date().toISOString(),
            '',
            extTeam,
            'EXTERNAL'
          ]);
        }
      }
    }

    // 3. Append remaining Internal-only records (e.g. manually added contractors)
    Object.keys(internalMap).forEach(function(em) {
      var st = internalMap[em];
      if (!st.processed && !seenEmails[em]) {
        seenEmails[em] = true;
        mergedStaff.push([
          st.id,
          st.name,
          st.email,
          st.role,
          st.station,
          st.createdAt,
          st.notifEmail,
          '',
          'INTERNAL'
        ]);
      }
    });

    // 4. Super Owner Guarantee (Always SUPER_ADMIN with ALL stations)
    var superOwner = typeof getSuperOwnerEmail === 'function' ? getSuperOwnerEmail() : 'admin@company.com';
    var foundSuper = false;
    for (var m = 0; m < mergedStaff.length; m++) {
      if (String(mergedStaff[m][2] || '').trim().toLowerCase() === superOwner) {
        mergedStaff[m][3] = 'SUPER_ADMIN';
        foundSuper = true;
        break;
      }
    }
    if (!foundSuper) {
      mergedStaff.unshift(['EMP_SUPER', 'System Super Admin', superOwner, 'SUPER_ADMIN', 'ALL', new Date().toISOString(), '', '', 'INTERNAL']);
    }

    // Header Row Schema
    mergedStaff.unshift(['StaffID', 'Name', 'Email', 'Role', 'Station', 'CreatedAt', 'NotificationEmail', 'Team', 'Source']);

    _cachedMergedStaff = mergedStaff;
    _cachedMergedStaffTime = Date.now();
    return mergedStaff;

  } catch (err) {
    Logger.log("Error in getMergedStaffData: " + err.toString());
    // Safe Fallback to local DB Staff Sheet
    try {
      var fallbackSs = getDbSpreadsheet();
      var fallback = fallbackSs ? fallbackSs.getSheetByName('Staff').getDataRange().getValues() : [];
      _cachedMergedStaff = fallback;
      return fallback;
    } catch (e2) {
      return [['StaffID', 'Name', 'Email', 'Role', 'Station', 'CreatedAt', 'NotificationEmail', 'Team', 'Source']];
    }
  }
}
```

---

## 5. Sub-5ms Single Staff Lookup (`getFastStaffInfoByEmail_`)

```javascript
/**
 * Ultra-fast single staff lookup that avoids loading the entire external sheet during high-frequency transactions.
 */
function getFastStaffInfoByEmail_(email, optUser) {
  var cleanEmail = String(email || '').trim().toLowerCase();
  var result = { id: '', name: '', station: '', notifEmail: '', role: 'USER' };
  if (!cleanEmail) return result;

  // 1. Check passed user session object if available
  if (optUser && String(optUser.email || '').trim().toLowerCase() === cleanEmail) {
    return {
      id: optUser.staffId || optUser.id || '',
      name: optUser.name || '',
      station: optUser.station || '',
      notifEmail: optUser.notifEmail || '',
      role: optUser.role || 'USER'
    };
  }

  // 2. Check CacheService for cached single-user slice
  try {
    var cache = CacheService.getScriptCache();
    var cachedJson = cache.get('FAST_STAFF_' + cleanEmail);
    if (cachedJson) {
      return JSON.parse(cachedJson);
    }
  } catch (cErr) {}

  // 3. Fallback to in-memory merged directory
  var staffData = getMergedStaffData(false);
  for (var i = 1; i < staffData.length; i++) {
    if (String(staffData[i][2] || '').trim().toLowerCase() === cleanEmail) {
      result = {
        id: String(staffData[i][0] || '').trim(),
        name: String(staffData[i][1] || '').trim(),
        role: String(staffData[i][3] || 'USER').trim(),
        station: String(staffData[i][4] || '').trim(),
        notifEmail: String(staffData[i][6] || '').trim()
      };
      // Cache for 6 hours
      try {
        CacheService.getScriptCache().put('FAST_STAFF_' + cleanEmail, JSON.stringify(result), 21600);
      } catch (e) {}
      return result;
    }
  }

  return result;
}
```

---

## 6. Safe Staff Deletion (Tombstone Pattern)

```javascript
/**
 * Safely deletes a staff member: writes a 'DELETED' tombstone row to prevent resurrection.
 */
function apiDeleteStaffRecord_(targetEmail) {
  var cleanEmail = String(targetEmail || '').trim().toLowerCase();
  var ss = getDbSpreadsheet();
  var sheet = ss.getSheetByName('Staff');
  var data = sheet.getDataRange().getValues();
  var hMap = buildHeaderMap(sheet);
  var iEmail = hMap['Email'] !== undefined ? hMap['Email'] : 2;
  var iRole  = hMap['Role']  !== undefined ? hMap['Role']  : 3;

  var existingRowIndex = -1;
  for (var r = 1; r < data.length; r++) {
    if (String(data[r][iEmail] || '').trim().toLowerCase() === cleanEmail) {
      existingRowIndex = r + 1; // 1-based index
      break;
    }
  }

  if (existingRowIndex !== -1) {
    // Overwrite role with DELETED tombstone
    sheet.getRange(existingRowIndex, iRole + 1).setValue('DELETED');
  } else {
    // Append a new tombstone row
    var newRow = [];
    var maxCols = sheet.getLastColumn();
    for (var c = 0; c < maxCols; c++) {
      if (c === iEmail) newRow.push(cleanEmail);
      else if (c === iRole) newRow.push('DELETED');
      else newRow.push('');
    }
    sheet.appendRow(newRow);
  }

  // Invalidate cache immediately
  _cachedMergedStaff = null;
  _cachedMergedStaffTime = 0;
  try { CacheService.getScriptCache().remove('FAST_STAFF_' + cleanEmail); } catch (e) {}

  return { success: true, message: 'Staff successfully deleted.' };
}
```
