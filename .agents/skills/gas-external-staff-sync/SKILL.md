---
name: gas-external-staff-sync
description: Connect, map, filter, merge, and cache staff data from an external master Google Sheet (e.g. GS Manpower Directory) into Google Apps Script enterprise systems. Use when integrating an external employee directory, merging local RBAC roles with external staff sheets, setting up dynamic column auto-detection, handling GHA/VDR users, implementing tombstone deletions, or optimizing sub-second staff lookups.
---

# External Staff Sheet Synchronization & Integration Blueprint

Engineering guide and reference architecture for connecting, mapping, filtering, merging, and caching staff directory data from an external master Google Spreadsheet into Google Apps Script (GAS) applications backed by Google Sheets.

This pattern is modeled after the production-tested AirAsia Guest Services (GS) Acknowledgement System, bridging centralized HR/Manpower directory sheets with local application databases.

For copy-ready Google Apps Script functions, see [`references/code-templates.md`](references/code-templates.md).

---

## 1. Core Mental Model: The Hybrid Directory Pattern

Enterprise GAS applications frequently face a structural tension:
- **Centralized HR / Manpower Sheet** is managed by central operations or HR. It contains official employee master data (Staff ID, Full Name, Official Email, Department, Base Station, Active Status). The application **must not** modify or write to this sheet (Read-Only).
- **Local Application Database (`Staff` tab)** needs custom operational attributes: application roles (`SUPER_ADMIN`, `STATION_ADMIN`, `USER`), station reassignments, personal notification emails (e.g., Gmail for Ground Handling Agents), and local access grants.

```
┌───────────────────────────────────────────────┐
│  External Master Sheet (HR / Manpower)        │  ◄── Read-Only (Official records,
│  - StaffID, Name, Email, Station, Status, Loc │      Active/Inactive, Base Station)
└───────────────────────┬───────────────────────┘
                        │ Read & Filter (DOM only, Active only)
                        ▼
┌───────────────────────────────────────────────┐
│  Sync & Merging Engine (StaffService.gs)      │
│  - Dynamic column mapping (fuzzy + sample)    │  ◄── Dual Identity Resolution:
│  - Email-First matching, StaffID/Alias fallback│     (Exact Email > Staff ID > Alias)
│  - Tombstone deletion protection ('DELETED')  │
└───────────────────────┬───────────────────────┘
                        ▲
                        │ Read Local Overrides & Roles
┌───────────────────────┴───────────────────────┐
│  Local Database ('Staff' Sheet in DB)         │  ◄── Read/Write (Custom roles,
│  - Roles (SUPER_ADMIN, STATION_ADMIN, USER)   │      Station overrides, GHA emails,
│  - NotificationEmail, Tombstone 'DELETED' rows│      Local staff additions)
└───────────────────────┬───────────────────────┘
                        ▼
┌───────────────────────────────────────────────┐
│  Two-Tier Cache Layer                         │
│  - In-Memory RAM Cache (STAFF_CACHE_TTL_MS)   │  ◄── Ultra-fast retrieval (< 5ms)
│  - CacheService Bucket Partitioning           │      No external sheet hit on ACK
└───────────────────────────────────────────────┘
```

---

## 2. Five-Stage Synchronization Lifecycle

### Stage 1: Dynamic Configuration & Sheet Discovery
1. **Config Resolution**: Retrieve the External Sheet ID dynamically:
   - Check the `Settings` sheet / `ScriptProperties` first (`EXTERNAL_STAFF_SHEET_ID`).
   - Fall back to static `CONFIG.externalStaffSheetId` in `Constants.gs`.
2. **Sheet Discovery (`findExternalStaffSheet`)**: Never rely on a single hardcoded tab name.
   - Match `'GUEST SERVICE STAFF INFORMATION'` exactly.
   - Case-insensitive search across all sheet tabs.
   - Substring match on `'staff information'`.
   - Fall back to the first sheet `sheets[0]` if no match is found.
3. **Graceful Degradation**: Always wrap the external spreadsheet open call in `try...catch`. If the external sheet is temporarily down, throws a timeout, or has permission issues, fall back seamlessly to the local `Staff` sheet without crashing user sessions.

### Stage 2: Dynamic Column Auto-Detection & Heuristics
Central sheets evolve over time (columns get reordered, renamed, or inserted). The integration engine must auto-resolve column positions dynamically:

1. **Header Alias Matching**:
   Clean headers (`header.trim().toLowerCase().replace(/[\s_\-\.\#]+/g, '')`) and test against alias groups:
   - **Email**: `email`, `staffemail`, `e-mail`, `mail`
   - **Station**: `station`, `stn`, `airport`
   - **StaffID**: `staffid`, `empid`, `id`, `employeeid`, `staff_id`
   - **Name**: `name`, `staffname`, `fullname`, `employeename`
   - **Team**: `team`, `section`, `group`, `subdepartment`, `ทีม`
   - **Location**: `loc`, `location`, `type`, `dom/int`, `dom`
   - **Active**: `status`, `active`, `staffstatus`
   - **CreatedAt**: `createdat`, `joineddate`, `startdate`, `joined`

2. **Smart 50-Row Content Inspection (Heuristic Fallback)**:
   If a header is missing or unmapped, scan sample data in rows 1 to 50:
   - **Email**: Column with highest frequency of `@airasia.com` or `@`.
   - **Station**: Column containing recognized 3-letter IATA station codes (`DMK`, `HKT`, `CNX`, etc.).
   - **StaffID**: Column matching numeric ID patterns (e.g., 4 to 8 digits).

### Stage 3: Filtering & Normalization
Apply strict business validation before admitting records into the directory:
1. **Location Scope**: Only include domestic staff (`loc === 'DOM'`). Exclude international stations or corporate branches unless explicitly required.
2. **Status Filter**: Ignore inactive, resigned, or departed personnel:
   - Check if `active` column contains `INACTIVE`, `RESIGN`, `RESIGNED`, `TERMINATED`, `LEFT`, `QUIT`, `DELETED`, `FALSE`, or `NO`.
3. **Identity Cleaning**:
   - `cleanEmail`: lowercase and trimmed.
   - `cleanValidStaffId_`: strip formatting, normalize leading zeros, strip non-numeric noise (except valid alphanumeric employee codes).
   - `name`: collapse redundant whitespace.

### Stage 4: Dual Identity Merging & Tombstones
Combine external records with local `Staff` database rows:

1. **Matching Priority**:
   - **Priority 1: Exact Email match** (`cleanEmail === localEmail`).
   - **Priority 2: Staff ID match** (`cleanStaffId === localStaffId`) verified by name similarity (`areSameStaffIdentityByName_`).
   - **Priority 3: Known Alias dictionary** (`GLOBAL_KNOWN_ALIASES`).
2. **Field Inheritance**:
   - **Station**: External Sheet is authoritative for physical base station. Fall back to local only if external is blank.
   - **Name**: Use `preferFullStaffName_` to select the formal full name (avoiding truncated or nickname variants).
   - **Role**: Local `Staff` sheet is authoritative (`SUPER_ADMIN`, `STATION_ADMIN`, `USER`). Default new external staff to `USER`.
   - **Source Tag**: Tag rows with `'EXTERNAL'` (synced) or `'INTERNAL'` (locally added).
3. **The Deletion Tombstone Invariant**:
   - *Problem*: If an administrator deletes a staff member in the application, fetching the external sheet on the next refresh would resurrect them.
   - *Solution*: Deleting an external staff member writes a tombstone record with `Role = 'DELETED'` into the local `Staff` sheet.
   - The merge loop maintains a set of `deletedEmails` and `deletedIds`. Any external row matching a tombstone is strictly skipped and excluded from merged output.
4. **Super Owner Guarantee**:
   - The primary system administrator (`getSuperOwnerEmail()`) must always exist in the merged directory with `Role = 'SUPER_ADMIN'` and `Station = 'ALL'`, even if absent from the external sheet.

### Stage 5: GHA (Ground Handling Agent) & VDR Integration
Ground Handling Agents (third-party ground operators) have distinct operational requirements:
1. **Detection**:
   - Email starts with `vdr-` or `vdr_` (Virtual Domain Routing).
   - Non-corporate external email domains (e.g., `@gmail.com`, `@partner.com`).
   - Belongs to designated outsourced ground handling teams.
2. **Security Constraint**:
   - GHA staff are strictly locked to `USER` role and cannot be elevated to Station Admin or Super Admin.
3. **Dual Email Routing**:
   - **With VDR**: Requires a `NotificationEmail` (personal Gmail) for reminder notifications because staff do not log into corporate mailboxes.
   - **Without VDR**: Notification email is automatically set to their primary login email.

---

## 3. High-Performance Caching Architecture

Reading an external spreadsheet with thousands of rows via `SpreadsheetApp.openById()` takes **800ms - 2,500ms**, which will cause HTTP timeouts if executed on every user request.

### In-Memory Cache (RAM)
- Global script variable `_cachedMergedStaff` and timestamp `_cachedMergedStaffTime`.
- TTL: 5 minutes (`STAFF_CACHE_TTL_MS = 300000`).
- If valid and `!forceRefresh`, returns in < 1ms.

### CacheService Partition Buckets
- For multi-instance execution, serialize staff records into `CacheService.getScriptCache()`.
- Chunk large directories into 100KB bucket slices (`STAFF_DIR_BUCKET_0`, `STAFF_DIR_BUCKET_1`) to respect GAS cache limits.

### Ultra-Fast Single Lookup (`getFastStaffInfoByEmail_`)
- Critical for high-volume endpoints like `apiAcknowledge` or `apiGetMyPending`:
- Looks up user metadata directly from the current session or a dedicated email-keyed cache (`CacheService.getUserCache()`).
- Bypasses opening the external spreadsheet completely, executing in **< 5ms**.

### Cache Invalidation Hooks
Clear both in-memory and CacheService entries whenever:
- An admin edits or deletes a staff record (`apiAddStaff`, `apiUpdateStaffRole`, `apiDeleteStaff`).
- A manual "Sync Staff Now" button is clicked in the Settings UI (`forceRefresh = true`).

---

## 4. Merged Output Schema

All components consuming the staff directory receive a standardized 2D array:

| Index | Column Header | Type | Description |
|---|---|---|---|
| 0 | `StaffID` | String | Normalized Employee ID (e.g. `'102345'`) |
| 1 | `Name` | String | Full employee name (formal preferred) |
| 2 | `Email` | String | Primary corporate login email (lowercase) |
| 3 | `Role` | String | `'SUPER_ADMIN'`, `'STATION_ADMIN'`, or `'USER'` |
| 4 | `Station` | String | 3-letter IATA code (e.g. `'DMK'`, `'HKT'`) or `'ALL'` |
| 5 | `CreatedAt` | String/Date | Timestamp of record creation or join date |
| 6 | `NotificationEmail` | String | Secondary email for GHA notifications / alerts |
| 7 | `Team` | String | Department / Section name (e.g. `'Ramp'`, `'Guest Services'`) |
| 8 | `Source` | String | `'EXTERNAL'` (Master Sheet sync) or `'INTERNAL'` (Local DB only) |

---

## 5. Troubleshooting & Operational Runbook

| Symptom | Root Cause | Remediation |
|---|---|---|
| **External staff not appearing** | Missing `loc === 'DOM'` or inactive status in external sheet | Check external row: ensure Location is `DOM` and Status is not marked `RESIGN`/`INACTIVE`. |
| **Deleted staff reappears** | Tombstone row missing from local `Staff` sheet | Verify local `Staff` tab has a row with the staff email and `Role = 'DELETED'`. |
| **GHA staff not receiving notifications** | Missing `NotificationEmail` on VDR account | Ensure `NotificationEmail` is populated in local `Staff` tab or passed in `apiAddStaff`. |
| **Sync latency / Timeout on API** | External spreadsheet opened inside transactional calls | Use `getFastStaffInfoByEmail_` instead of `getMergedStaffData` in user-facing endpoints. |
| **Column headers mismatched** | HR modified column titles in the Master Sheet | Check `resolveExternalStaffColumns` heuristics; add new header aliases if needed. |
| **Permission Denied on External Sheet** | Script runner lacks access to external spreadsheet ID | Ensure the Google Apps Script project or executing account has at least **Viewer** access to the external sheet. |
