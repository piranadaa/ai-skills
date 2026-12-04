---
name: iib-app-builder
description: End-to-end blueprint and code generator for enterprise web apps mirroring the exact functional architecture, backend services, and Liquid Glass HTML/CSS design of the AirAsia Ground Operations IIB System. Use when creating or cloning an acknowledgement, bulletin distribution, compliance tracking, SOP, or operational portal with identical functionality and HTML UI.
---

# IIB App Builder — Architecture & UI Blueprint

A comprehensive, production-grade skill for building or cloning enterprise operational web applications that replicate the exact **architecture, workflows, business logic, and Liquid Glass HTML/CSS frontend** of the **AirAsia Ground Operations IIB Acknowledgement System**.

The stack is **Google Apps Script (GAS) + Google Sheets (7-Tab Database) + Google Drive (File Storage) + HTML5/CSS3/ES6 Single Page Application (SPA)**.

---

## 📚 Deep Reference Manuals

This skill provides copy-ready, production-verified reference files containing the complete source code, styling, and logic:

1. **[`references/html-ui-templates.md`](references/html-ui-templates.md)**: Complete HTML structure for `Index.html` (SPA Shell, Glass Navbar, Collapsible Sidebar, KPI Cards, Tab Views, Admin Modals), `Acknowledge.html` (Mobile-responsive 1-click ack page with Drive viewer, Countdown HUD, GHA PIN modal, late explanation modal), and `Settings.html`.
2. **[`references/css-liquid-glass.md`](references/css-liquid-glass.md)**: Full Liquid Glass 2.0 Design System tokens (`#E31E24`, `#8B0000`, `#D4AF37`), `backdrop-filter: blur(28px)`, ambient drifting orbs, glass cards, animated status pills, and responsive breakpoints.
3. **[`references/frontend-javascript.md`](references/frontend-javascript.md)**: Client-side state machine, `runWithSmartRetry` (jittered exponential backoff), `initLiquidGlassDropdowns` (native `<select>` replacement engine), 5-day SLA countdown HUD, and O(1) multi-station compliance indexing.
4. **[`references/backend-services.md`](references/backend-services.md)**: Copy-ready GAS backend implementations for all 17 `.gs` files (Two-Phase Fast Ack, 6-digit GHA PIN validation, 100% individual reminders with deduplication, ISO A4 Landscape PDF generator, Zero-Trust RBAC).
5. **[`references/database-schema.md`](references/database-schema.md)**: 7-tab Google Sheets database schema, column mappings, data dictionaries, and auto-initialization scripts.
6. **[`references/cloning-guide.md`](references/cloning-guide.md)**: Step-by-step runbook for adapting this architecture to any document type (SOP, Safety Notice, Maintenance Bulletin, HR Policy).

---

## 🏗️ 23-File Modular Architecture Overview

Split backend and frontend responsibilities into 23 clasp-ready modules:

```
├── Backend (.gs — 16 Files)
│   ├── Constants.gs              # App configuration, sheet IDs, drive folder IDs, roles, cache keys
│   ├── Code.gs                   # doGet(e) router (?ack=<ID>, ?settings=1, portal), DB init & cleanup
│   ├── Auth.gs                   # Zero-trust server-side RBAC & column index resolver
│   ├── SharedUtilsService.gs     # ID normalization, 5-day SLA cutoff calculator, safe email wrapper
│   ├── AcknowledgeService.gs     # Phase 1 instant write (<500ms) + Phase 2 async PDF generation
│   ├── IibService.gs             # Document creation, Base64 Drive upload, edit, delete, station fanout
│   ├── EmailService.gs           # Hybrid initial broadcast (Group + Individual) & mailto: fallbacks
│   ├── ReminderService.gs        # 100% individual auto-reminders, deduplication, 4.5m queue
│   ├── GhaPasswordService.gs     # 6-digit PIN per (Doc, Station), email reply ACK processing
│   ├── AuditPdfService.gs        # Station & ALL-Stations ISO A4 Landscape Audit PDFs & Leaderboard
│   ├── StaffService.gs           # Master staff sheet merge, DOM station filter, DMK deduplication
│   ├── DashboardService.gs       # Compact 2D array payload transport with CacheService
│   ├── ArchiveService.gs         # 3-month automated archive trigger & seamless Archive Bridge
│   ├── AdminActivityService.gs   # 30-day rolling security audit trail
│   ├── SettingsService.gs        # Dynamic key-value configuration backed by Settings sheet
│   └── Tests.gs                  # Built-in unit and integration test runner
│
└── Frontend (.html — 7 Files)
    ├── Index.html                # Main SPA Shell (Navbar, Sidebar, KPIs, Tabs, Admin Modals)
    ├── Acknowledge.html          # Standalone 1-click mobile acknowledgement view (?ack=<ID>)
    ├── Settings.html             # Superadmin runtime settings editor (?settings=1)
    ├── Stylesheet.html           # AirAsia Red & Liquid Glass 2.0 theme (blur, glow, shadows)
    ├── JavaScript.html           # SPA state engine, dropdowns, countdown timer, smart retry
    ├── SharedUtils.html          # Isomorphic normalization and formatters
    └── GS-IIB-Presentation.html  # Executive presentation deck
```

---

## ⚙️ Core Operational Invariants & Rules

When building or modifying an application using this skill, **you MUST enforce these 7 core invariants**:

### 1. Two-Phase Sub-Second Acknowledgement
- **Phase 1 (`apiAcknowledge`)**: Must complete in under 500ms. Acquire a short script lock (`LockService.getScriptLock()`), update only the target row (`sheet.getRange(rowIdx, 1, 1, width).setValues([row])`), flush, and return immediately.
- **Phase 2 (`apiPostAcknowledgeTasks`)**: Triggered asynchronously from the browser via `setTimeout(..., 50)` after Phase 1 succeeds. Handles heavy Late Explanation PDF generation and Station/ALL completion checks in the background.

### 2. 5-Day SLA Enforcement
- **Formula**: `Issue Date = Day 1`. Deadline is Day 5 at `23:59:59` Asia/Bangkok (`IssuedDate + 4 calendar days`).
- Past cutoff requires a mandatory `LateReason` selection (or GHA PIN) before the submit button is enabled, generating an immutable Late Note PDF.
- If a document reaches `100%` compliance after the SLA deadline, it **must** display a green `Completed` badge, not `OVERDUE`. Reserve `OVERDUE` strictly for documents with `pct < 100%` past deadline.

### 3. Zero-Trust Server-Side RBAC
- Never trust client-supplied email or role parameters. Always resolve the actor via `Session.getActiveUser().getEmail()` inside `getRealUserInfo()`.
- Superadmin has global visibility across all 20 DOM stations. Station Admins are strictly scoped to their own station. Frontline staff only see documents targeted to their station or `ALL`.

### 4. 100% Individual Direct Auto-Reminders with Deduplication
- Automated daily reminders (08:05 trigger) must send **individual direct emails** only to staff who still have `Pending` items. **Never send reminder blasts to the Mail Group**.
- Deduplicate recipients using `getAlreadySentReminderEmailsToday_()` (`CacheService` + `PropertiesService` + Gmail Sent scan) so re-running the trigger on the same day never sends duplicate emails.
- Handle GAS 6-minute execution limits gracefully using a resumption queue (`IIB_DAILY_REMINDER_QUEUE_V3`).

### 5. GHA (Ground Handling Agent) Support
- GHA staff without corporate Google Workspace logins are supported via:
  1. **6-Digit Dynamic PIN**: Station-specific PIN generated per document, entered on the web portal.
  2. **Email Reply ACK**: Sending an email reply matching `IIB-ACK | <DocID> | <Email> | <6-digit PIN>` processed by a 10-minute trigger.
  3. **`mailto:` Quick Button**: Pre-filled link in the announcement email body.

### 6. Liquid Glass UI & Accessibility
- The UI must use the authentic AirAsia Crimson (`#E31E24`, `#8B0000`) and Gold (`#D4AF37`) palette with `backdrop-filter: blur(28px)`.
- All native `<select>` dropdowns must be automatically enhanced via `initLiquidGlassDropdowns()` with custom popover menus that flip upward near screen edges and support live search.

### 7. Resilient Data Transport
- All `google.script.run` calls must be wrapped in `runWithSmartRetry()` with 5 retry attempts and $\pm 30\%$ random jitter (`[800, 1500, 2500, 4000, 6000]ms`) to eliminate concurrency locks.
- Initial portal load must fetch all data in a single unified RPC bundle (`getInitialPortalBundle()`).
