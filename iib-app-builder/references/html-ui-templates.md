# Production HTML UI Templates

This reference contains copy-ready, production-grade HTML templates for the **AirAsia Ground Operations IIB Application Architecture**.

---

## 1. `Index.html` — Main Single Page Application (SPA) Shell

```html
<!DOCTYPE html>
<html lang="en">
<head>
  <base target="_top">
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, viewport-fit=cover">
  <title><?= CONFIG.APP_TITLE ?> | AirAsia Ground Operations</title>

  <!-- Google Web Fonts: Prompt (Thai/Eng), Plus Jakarta Sans, Inter, JetBrains Mono -->
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&family=Plus+Jakarta+Sans:wght@500;600;700;800;900&family=Prompt:wght@300;400;500;600;700&family=JetBrains+Mono:wght@500;600&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">

  <!-- Include Modular Stylesheet -->
  <?!= include('Stylesheet'); ?>
</head>
<body>

  <!-- Floating Ambient Liquid Glow Background Orbs -->
  <div class="ambient-orb ambient-orb-top"></div>
  <div class="ambient-orb ambient-orb-bottom"></div>

  <!-- Loading Overlay -->
  <div class="loading-overlay" id="loadingOverlay">
    <div class="loading-spinner"></div>
    <div class="loading-text" id="loadingText">Connecting to AirAsia Operations Network…</div>
  </div>

  <!-- Toast Notification Container -->
  <div class="toast-container" id="toastContainer" aria-live="polite"></div>

  <!-- ==================== TOP NAVIGATION BAR ==================== -->
  <nav class="navbar">
    <div class="logo-wrapper">
      <div class="airasia-app-icon-badge" title="AirAsia Ground Operations">
        <!-- AirAsia Script Vector Logo -->
        <svg viewBox="0 0 300 300" class="airasia-nav-logo" xmlns="http://www.w3.org/2000/svg">
          <circle cx="150" cy="150" r="145" fill="#E31E24" />
          <path fill="#FFFFFF" d="M109.494,121.304c3.279-0.593,5.716,1.4,5.471,4.431 c-0.245,3.027-3.111,5.985-6.384,6.57c-3.258,0.581-5.716-1.412-5.456-4.445C103.374,124.828,106.221,121.904,109.494,121.304 M74.235,143.04c2.838-10.566,6.273-21.355,9.672-29.411c-6.849,8.978-14.188,20.401-20.801,31.806 C66.955,144.534,70.699,143.735,74.235,143.04 M132.566,134.806c2.556-0.465,8.297,3.01,5.551,6.23 c-2.854,3.313-6.074,2.652-11.129,4.762c-2.865,1.188-5.063,3.753-8.201,8.268c-3.99,5.854-5.818,11.588-6.146,15.897 c-0.027,1.279-0.129,1.918-0.805,2.359c-6.68,4.363-8.735,1.084-8.566-2.924c0.043-0.946,0.374-2.442,0.964-4.284 c-5.14,7.707-9.69,11.605-12.666,12.14c-3.989,0.721-6.24-2.048-5.811-7.171c0.196-2.33,0.897-5.069,2.202-8.521 c1.368-3.505,3.524-8.297,5.52-12.223c0.509-1.023,1.001-2.005,1.415-2.884c-3.028,0.585-7.324,1.473-12.381,2.626 c-0.068,0.166-0.125,0.257-0.187,0.267c-2.149,10.038-2.318,13.822-3.476,22.574c-0.49,3.828,0.248,7.946-4.311,8.575 c-4.558,0.661-6.071-4.033-6.098-8.041c-0.059-4.081,0.695-8.985,3.579-20.856c-4.736,1.206-9.742,2.593-14.696,4.114 c-0.07,0.111-0.119,0.169-0.119,0.169c-8.227,15.06-16.347,33.694-17.69,39.72c-1.071,4.831-3.254,6.311-6.466,4.911 c-3.206-1.405-5.073-4.635-3.907-8.236c2.113-6.464,8.548-20.973,14.28-31.386c-0.043,0.019,0-0.125,0.135-0.389 c-4.201,1.632-8.107,3.382-11.521,5.264c-2.251,1.212-5.077,0.092-5.619-2.422c-0.388-1.783-1.24-5.304,3.121-7.218 c6.588-2.88,13.715-5.319,20.834-7.379c15.119-25.437,33.911-51.608,39.315-51.13c2.339,0.202,1.969,2.73,4.032,5.021 c2.036,2.281,2.333,3.678-0.104,9.725c-4.997,12.412-4.599,9.521-9.394,28.884c8.793-1.458,16.447-2.299,17.164-2.41 c2.427-0.345,6.604,1.308,4.396,6.048c0,0-2.314,4.075-3.227,5.82c-1.65,2.887-3.791,7.226-5.083,10.158 c-0.821,1.729-1.194,3.051-1.261,4.019c-0.067,0.629,0.169,0.985,0.677,0.894c0.673-0.122,1.66-0.849,2.85-2.081 c1.157-1.353,5.064-4.558,12.047-16.323l1.843-3.812c0.594-1.136,1.445-3.138,1.607-4.057c0.193-1.366,0.245-1.721,1.387-2.44 c1.843-1.176,5.174-2.149,7.097-0.894c1.81,1.197,1.341,3.365-0.162,5.995C129.642,135.312,131.207,135.03,132.566,134.806" />
        </svg>
      </div>
      <div>
        <div class="brand-title">GS IIB ACKNOWLEDGEMENT</div>
        <div class="brand-subtitle">Ground Operations Distribution &amp; Compliance</div>
      </div>
    </div>

    <div class="nav-right">
      <!-- Quick Station Indicator Pill -->
      <div class="station-chip" id="userStationChip">
        <i class="fa-solid fa-location-dot"></i>
        <span id="navStationName">DMK</span>
      </div>

      <!-- User Identity Chip -->
      <div class="user-chip" id="userInfoPill">
        <div class="user-avatar" id="navAvatar">U</div>
        <div class="user-meta">
          <div class="user-email" id="navUserEmail">loading…</div>
          <div class="user-role" id="navUserRole">Staff</div>
        </div>
      </div>

      <!-- Admin Action: New Document Trigger -->
      <button type="button" class="btn btn-primary" id="btnOpenNewIibModal" style="display:none;" onclick="openNewIibModal()">
        <i class="fa-solid fa-plus"></i>
        <span>New Bulletin</span>
      </button>
    </div>
  </nav>

  <!-- ==================== MAIN APPLICATION LAYOUT ==================== -->
  <div class="app-layout">

    <!-- Collapsible Glass Sidebar -->
    <aside class="sidebar" id="mainSidebar">
      <ul class="nav-links">
        <li class="nav-item active" data-tab="home" onclick="switchTab('home')">
          <i class="fa-solid fa-inbox"></i>
          <span>My Tasks</span>
          <span class="badge badge-pending" id="sidebarPendingCount">0</span>
        </li>
        <li class="nav-item" data-tab="all" onclick="switchTab('all')">
          <i class="fa-solid fa-newspaper"></i>
          <span>All Bulletins</span>
        </li>
        <li class="nav-item admin-only" data-tab="admin" onclick="switchTab('admin')" style="display:none;">
          <i class="fa-solid fa-chart-pie"></i>
          <span>Compliance &amp; Audit</span>
        </li>
        <li class="nav-item admin-only" data-tab="staff" onclick="switchTab('staff')" style="display:none;">
          <i class="fa-solid fa-users"></i>
          <span>Staff Directory</span>
        </li>
        <li class="nav-item superadmin-only" data-tab="settings" onclick="switchTab('settings')" style="display:none;">
          <i class="fa-solid fa-gear"></i>
          <span>System Settings</span>
        </li>
        <li class="nav-item" data-tab="guide" onclick="switchTab('guide')">
          <i class="fa-solid fa-circle-question"></i>
          <span>Operation Guide</span>
        </li>
      </ul>
    </aside>

    <!-- Main Content Stage -->
    <main class="content-stage">

      <!-- 4-Card Unified Operational KPI Header -->
      <section class="kpi-grid">
        <div class="kpi-card">
          <div class="kpi-icon icon-red"><i class="fa-solid fa-bullhorn"></i></div>
          <div class="kpi-info">
            <div class="kpi-value" id="kpiTotalPublished">0</div>
            <div class="kpi-label">Active Bulletins</div>
          </div>
        </div>
        <div class="kpi-card">
          <div class="kpi-icon icon-amber"><i class="fa-solid fa-clock"></i></div>
          <div class="kpi-info">
            <div class="kpi-value" id="kpiPendingPersonal">0</div>
            <div class="kpi-label">My Pending Items</div>
          </div>
        </div>
        <div class="kpi-card">
          <div class="kpi-icon icon-green"><i class="fa-solid fa-check-double"></i></div>
          <div class="kpi-info">
            <div class="kpi-value" id="kpiCompletedRate">0%</div>
            <div class="kpi-label">My Compliance Rate</div>
          </div>
        </div>
        <div class="kpi-card admin-only" style="display:none;">
          <div class="kpi-icon icon-gold"><i class="fa-solid fa-plane-circle-check"></i></div>
          <div class="kpi-info">
            <div class="kpi-value" id="kpiStationsCompliant">0/20</div>
            <div class="kpi-label">Stations 100% Complete</div>
          </div>
        </div>
      </section>

      <!-- TAB 1: MY TASKS (HOME) -->
      <section class="tab-pane active" id="tab-home">
        <div class="pane-header">
          <div>
            <h2 class="pane-title">Personal Action Center</h2>
            <p class="pane-desc">Bulletins requiring your mandatory acknowledgement under AirAsia Flight Safety Policy.</p>
          </div>
          <div class="filter-actions">
            <button type="button" class="btn btn-secondary" onclick="refreshDashboard(true)">
              <i class="fa-solid fa-rotate-right"></i> Refresh
            </button>
          </div>
        </div>

        <div class="bulletin-cards-container" id="myPendingCardsContainer">
          <!-- Populated dynamically by JavaScript.html -->
          <div class="empty-state">
            <i class="fa-solid fa-circle-check empty-icon"></i>
            <h3>All Caught Up!</h3>
            <p>You have acknowledged all required operational bulletins.</p>
          </div>
        </div>
      </section>

      <!-- TAB 2: ALL BULLETINS -->
      <section class="tab-pane" id="tab-all">
        <div class="pane-header">
          <div>
            <h2 class="pane-title">All Operational Bulletins</h2>
            <p class="pane-desc">Master catalog of current and archived Ground Operations announcements.</p>
          </div>
          <div class="search-box">
            <i class="fa-solid fa-magnifying-glass"></i>
            <input type="text" id="allBulletinsSearch" placeholder="Search by Doc ID, Title, or Station…" oninput="filterAllBulletins()">
          </div>
        </div>

        <div class="table-card">
          <table class="data-table" id="allBulletinsTable">
            <thead>
              <tr>
                <th>Doc ID</th>
                <th>Issued Date</th>
                <th>Subject / Title</th>
                <th>Target Station</th>
                <th>Status</th>
                <th>My Status</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody id="allBulletinsTbody">
              <!-- Rendered via JavaScript.html -->
            </tbody>
          </table>
        </div>
      </section>

      <!-- TAB 3: COMPLIANCE & AUDIT (ADMIN ONLY) -->
      <section class="tab-pane admin-only" id="tab-admin" style="display:none;">
        <div class="pane-header">
          <div>
            <h2 class="pane-title">Station Acknowledgement Compliance</h2>
            <p class="pane-desc">Real-time SLA tracking, Station Completion Audit Reports, and Manual Intervention Controls.</p>
          </div>
          <div class="admin-filters">
            <!-- Custom Liquid Glass Dropdown -->
            <select id="adminStationFilter" onchange="onAdminStationFilterChange()">
              <option value="ALL">All Domestic Stations</option>
              <!-- Populated dynamically: DMK, HKT, CNX, KBV, UTH, etc. -->
            </select>
            <button type="button" class="btn btn-secondary" onclick="exportAdminComplianceCsv()">
              <i class="fa-solid fa-file-excel"></i> Export CSV
            </button>
          </div>
        </div>

        <div class="table-card">
          <table class="data-table" id="adminComplianceTable">
            <thead>
              <tr>
                <th>Doc ID</th>
                <th>Bulletin Title</th>
                <th>5-Day SLA Countdown</th>
                <th>Compliance Progress</th>
                <th>Station Breakdown</th>
                <th>Official Audit Report</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody id="adminComplianceTbody">
              <!-- Rendered via JavaScript.html -->
            </tbody>
          </table>
        </div>
      </section>

      <!-- TAB 4: STAFF DIRECTORY (ADMIN ONLY) -->
      <section class="tab-pane admin-only" id="tab-staff" style="display:none;">
        <div class="pane-header">
          <div>
            <h2 class="pane-title">Station Staff Directory</h2>
            <p class="pane-desc">Ground Operations personnel roster synchronized with Master External Sheet.</p>
          </div>
        </div>
        <div class="table-card">
          <table class="data-table" id="staffDirectoryTable">
            <thead>
              <tr>
                <th>Staff Name</th>
                <th>Email Address</th>
                <th>Station</th>
                <th>Role</th>
                <th>VDR Status</th>
                <th>Pending Tasks</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody id="staffDirectoryTbody">
              <!-- Rendered via JavaScript.html -->
            </tbody>
          </table>
        </div>
      </section>

    </main>
  </div>

  <!-- ==================== MODALS ==================== -->

  <!-- 1. NEW BULLETIN CREATION MODAL -->
  <div class="modal" id="newIibModal" role="dialog" aria-modal="true">
    <div class="modal-card">
      <div class="modal-header">
        <h3 class="modal-title">Publish New Operational Bulletin</h3>
        <button type="button" class="modal-close" onclick="closeModal('newIibModal')">&times;</button>
      </div>
      <form id="newIibForm" onsubmit="submitNewBulletin(event)">
        <div class="modal-body">
          <div class="form-group">
            <label class="form-label" for="newIibId">Document ID (e.g., IIB-2026-042)</label>
            <input type="text" class="form-control" id="newIibId" required placeholder="IIB-YYYY-XXX">
          </div>
          <div class="form-group">
            <label class="form-label" for="newIibTitle">Title / Subject</label>
            <input type="text" class="form-control" id="newIibTitle" required placeholder="Brief descriptive subject">
          </div>
          <div class="form-group">
            <label class="form-label" for="newIibDesc">Operational Summary</label>
            <textarea class="form-control" id="newIibDesc" rows="3" placeholder="Key directives and operational context…"></textarea>
          </div>
          <div class="form-row">
            <div class="form-group col-6">
              <label class="form-label" for="newIibStation">Target Station</label>
              <select class="form-control" id="newIibStation" required>
                <option value="ALL">ALL — Nationwide Domestic</option>
                <!-- Populated dynamically -->
              </select>
            </div>
            <div class="form-group col-6">
              <label class="form-label" for="newIibPriority">Priority Level</label>
              <select class="form-control" id="newIibPriority">
                <option value="Normal">Normal</option>
                <option value="Urgent">Urgent / Immediate Action</option>
              </select>
            </div>
          </div>
          <div class="form-group">
            <label class="form-label">Official PDF Attachment</label>
            <div class="file-drop-area" id="fileDropArea" onclick="document.getElementById('newIibFile').click()">
              <i class="fa-solid fa-cloud-arrow-up file-drop-icon"></i>
              <div class="file-drop-text" id="fileDropLabel">Click or drag &amp; drop PDF file here</div>
              <input type="file" id="newIibFile" accept="application/pdf" style="display:none;" onchange="handleFileSelect(this)">
            </div>
          </div>
        </div>
        <div class="modal-footer">
          <button type="button" class="btn btn-secondary" onclick="closeModal('newIibModal')">Cancel</button>
          <button type="submit" class="btn btn-primary" id="btnSubmitNewIib">
            <i class="fa-solid fa-paper-plane"></i> Publish &amp; Distribute
          </button>
        </div>
      </form>
    </div>
  </div>

  <!-- 2. MANUAL RECONCILIATION MODAL -->
  <div class="modal" id="manualReconcileModal" role="dialog" aria-modal="true">
    <div class="modal-card">
      <div class="modal-header">
        <h3 class="modal-title">Manual Staff Reconciliation</h3>
        <button type="button" class="modal-close" onclick="closeModal('manualReconcileModal')">&times;</button>
      </div>
      <form id="manualReconcileForm" onsubmit="submitManualReconcile(event)">
        <div class="modal-body">
          <input type="hidden" id="recIibId">
          <input type="hidden" id="recStaffEmail">
          <div class="form-group">
            <label class="form-label">Target Personnel</label>
            <div class="read-only-pill" id="recStaffLabel">—</div>
          </div>
          <div class="form-group">
            <label class="form-label" for="recActionType">Reconciliation Action</label>
            <select class="form-control" id="recActionType" required>
              <option value="EXEMPTED">Exempt (Leave / Sick / On Course)</option>
              <option value="PAPER_ACK">Offline Paper / Briefing Signed</option>
              <option value="TRANSFERRED">Transferred Station Before Release</option>
              <option value="RESIGNED">Resigned / Inactive Staff</option>
            </select>
          </div>
          <div class="form-group">
            <label class="form-label" for="recReason">Justification &amp; Notes (Mandatory for Audit)</label>
            <textarea class="form-control" id="recReason" rows="3" required placeholder="Provide reason or reference document number…"></textarea>
          </div>
        </div>
        <div class="modal-footer">
          <button type="button" class="btn btn-secondary" onclick="closeModal('manualReconcileModal')">Cancel</button>
          <button type="submit" class="btn btn-primary">Save Reconciliation</button>
        </div>
      </form>
    </div>
  </div>

  <!-- Include Frontend Logic Core -->
  <?!= include('JavaScript'); ?>
</body>
</html>
```

---

## 2. `Acknowledge.html` — Standalone 1-Click Mobile Acknowledgement View

This view is triggered via `doGet(e)` when `e.parameter.ack` is present (`https://script.google.com/.../exec?ack=IIB-2026-001`).

```html
<!DOCTYPE html>
<html lang="en">
<head>
  <base target="_top">
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, viewport-fit=cover">
  <meta name="theme-color" content="#E31E24">
  <title>GS IIB Acknowledgement | AirAsia Ground Operations</title>

  <!-- Typography -->
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&family=Plus+Jakarta+Sans:wght@600;700;800;900&family=Prompt:wght@400;500;600;700&family=JetBrains+Mono:wght@600&display=swap" rel="stylesheet">

  <style>
    /* Inlined High-Contrast Liquid Glass 2.0 Theme for Fast Mobile Rendering */
    :root {
      --aa-red: #E31E24;
      --aa-red-deep: #B10A10;
      --aa-black: #090D16;
      --aa-green: #059669;
      --aa-amber: #D97706;
      --glass-surface: rgba(255, 255, 255, 0.94);
      --glass-border: rgba(15, 23, 42, 0.16);
      --radius-xl: 28px;
      --radius-lg: 20px;
      --radius-md: 14px;
      --shadow-liquid: 0 16px 38px -6px rgba(9, 13, 22, 0.14), 0 6px 16px -2px rgba(227, 30, 36, 0.08);
    }
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body {
      font-family: 'Plus Jakarta Sans', 'Prompt', sans-serif;
      background: radial-gradient(1100px 600px at 100% 0%, rgba(227, 30, 36, 0.22), transparent 62%),
                  linear-gradient(180deg, #F1F5F9 0%, #E2E8F0 100%);
      background-attachment: fixed;
      min-height: 100vh;
      padding: 20px 16px calc(40px + env(safe-area-inset-bottom, 0px));
      color: #090D16;
    }
    .app { max-width: 480px; margin: 0 auto; display: flex; flex-direction: column; gap: 14px; }
    .liquid-card {
      background: var(--glass-surface);
      backdrop-filter: blur(28px);
      -webkit-backdrop-filter: blur(28px);
      border: 1px solid var(--glass-border);
      border-radius: var(--radius-lg);
      padding: 18px 20px;
      box-shadow: var(--shadow-liquid);
    }
    /* Masthead */
    .masthead {
      display: flex; align-items: center; gap: 14px; padding: 18px 20px;
      border-radius: var(--radius-xl);
      background: linear-gradient(135deg, #090D16 0%, #151D2E 42%, #B10A10 80%, #E31E24 100%);
      color: #fff;
    }
    .badge-icon { width: 44px; height: 44px; border-radius: 12px; background: #fff; display: flex; align-items: center; justify-content: center; }
    /* Timeline */
    .flight-timeline { display: flex; align-items: center; justify-content: space-between; margin-top: 14px; padding-top: 12px; border-top: 1px dashed rgba(15,23,42,0.15); }
    .timeline-label { font-size: 11px; font-weight: 700; color: #64748B; text-transform: uppercase; }
    .timeline-val { font-size: 13.5px; font-weight: 800; color: #090D16; font-family: 'JetBrains Mono', monospace; }
    /* HUD Countdown */
    .hud-display { display: grid; grid-template-columns: repeat(4, 1fr); gap: 8px; margin-top: 10px; }
    .hud-unit { background: #090D16; color: #fff; border-radius: 12px; padding: 10px 4px; text-align: center; }
    .hud-value { font-size: 26px; font-weight: 900; font-family: 'JetBrains Mono', monospace; color: #FF2A35; display: block; }
    .hud-label { font-size: 9px; font-weight: 800; text-transform: uppercase; letter-spacing: 1px; color: #94A3B8; }
    /* Buttons */
    .btn-submit {
      width: 100%; padding: 16px; border-radius: var(--radius-md); border: none; cursor: pointer;
      font-size: 16px; font-weight: 800; color: #fff;
      background: linear-gradient(135deg, #090D16 0%, #B10A10 55%, #E31E24 100%);
      box-shadow: 0 8px 24px rgba(227, 30, 36, 0.35);
      transition: transform 0.15s ease;
    }
    .btn-submit:active { transform: scale(0.98); }
    .btn-submit:disabled { opacity: 0.5; cursor: not-allowed; }
  </style>
</head>
<body>

  <div class="app">
    <!-- 1. Header Masthead -->
    <header class="masthead">
      <div class="badge-icon">
        <svg viewBox="0 0 300 300" width="32" height="32"><circle cx="150" cy="150" r="145" fill="#E31E24"/><path fill="#FFF" d="M109 121c3-.5 5 1 5 4s-3 6-6 7-6-1-5-4c0-4 3-7 6-7z"/></svg>
      </div>
      <div>
        <div style="font-size: 11px; font-weight: 800; letter-spacing: 1.5px; opacity: 0.85;">AIRASIA GROUND OPERATIONS</div>
        <div style="font-size: 16px; font-weight: 900;">Operational Bulletin Acknowledgement</div>
      </div>
    </header>

    <!-- 2. Bulletin Detail Card -->
    <section class="liquid-card">
      <div style="display:flex; justify-content:space-between; align-items:center;">
        <span style="background:rgba(227,30,36,0.1); color:#E31E24; font-weight:800; padding:4px 10px; border-radius:999px; font-size:11px;" id="detailDocId">DOC-ID</span>
        <span style="font-size:12px; font-weight:700; color:#64748B;" id="detailStation">DMK</span>
      </div>
      <h1 style="font-size:19px; font-weight:900; margin:10px 0 6px;" id="detailTitle">Loading Bulletin…</h1>
      <p style="font-size:13.5px; color:#334155; line-height:1.5;" id="detailDescription">Please review the official directive below.</p>

      <div class="flight-timeline">
        <div>
          <div class="timeline-label">Issued Date</div>
          <div class="timeline-val" id="detailIssuedDate">—</div>
        </div>
        <div style="text-align:right;">
          <div class="timeline-label">5-Day Deadline</div>
          <div class="timeline-val" id="detailDeadline">—</div>
        </div>
      </div>
    </section>

    <!-- 3. Cockpit 5-Day SLA Countdown -->
    <section class="liquid-card">
      <div style="display:flex; justify-content:space-between; align-items:center;">
        <span style="font-size:12px; font-weight:800; text-transform:uppercase; letter-spacing:1px; color:#475569;">Time Remaining</span>
        <span id="countdownStatusBadge" style="font-size:11px; font-weight:800; padding:3px 8px; border-radius:6px; background:#090D16; color:#fff;">Active SLA</span>
      </div>
      <div class="hud-display">
        <div class="hud-unit"><span class="hud-value" id="hudDays">0</span><span class="hud-label">Days</span></div>
        <div class="hud-unit"><span class="hud-value" id="hudHours">00</span><span class="hud-label">Hours</span></div>
        <div class="hud-unit"><span class="hud-value" id="hudMins">00</span><span class="hud-label">Mins</span></div>
        <div class="hud-unit"><span class="hud-value" id="hudSecs">00</span><span class="hud-label">Secs</span></div>
      </div>
    </section>

    <!-- 4. Official PDF Document Attachment -->
    <section class="liquid-card" id="pdfAttachmentSection">
      <div style="display:flex; align-items:center; justify-content:space-between;">
        <div>
          <div style="font-size:10px; font-weight:800; color:#B10A10; text-transform:uppercase;">Official Attachment</div>
          <div style="font-size:14px; font-weight:800;" id="pdfFilename">Directive_Document.pdf</div>
        </div>
        <a id="btnViewPdf" target="_blank" rel="noopener" style="padding:8px 14px; background:#090D16; color:#fff; text-decoration:none; border-radius:8px; font-size:12px; font-weight:800;">
          Open Document
        </a>
      </div>
    </section>

    <!-- 5. Late Explanation Form (Revealed only past 5-day cutoff) -->
    <section class="liquid-card" id="lateReasonSection" style="display:none; border-color:#D97706; background:#FFFBEB;">
      <div style="font-size:13px; font-weight:800; color:#92400E; margin-bottom:6px;">⚠️ SLA Window Elapsed — Mandatory Late Reason</div>
      <select id="lateReasonSelect" style="width:100%; padding:10px; border-radius:8px; border:1px solid #D97706; font-size:13px;" onchange="validateLateReason()">
        <option value="">Select Reason for Delayed Acknowledgement…</option>
        <option value="Annual Leave / Off Duty">Annual Leave / Off Duty</option>
        <option value="Sick Leave with Medical Cert">Sick Leave with Medical Cert</option>
        <option value="Initial / Recurrent Training">Initial / Recurrent Training</option>
        <option value="System / Network Access Issue">System / Network Access Issue</option>
        <option value="Late Roster Deployment">Late Roster Deployment</option>
      </select>
    </section>

    <!-- 6. 1-Click Action Confirmation -->
    <section class="liquid-card">
      <div style="font-size:12px; color:#475569; margin-bottom:12px; line-height:1.4;">
        By clicking below, you legally certify that you have read, understood, and agreed to adhere to this AirAsia Ground Operations directive.
      </div>
      <button type="button" class="btn-submit" id="btnSubmitAck" onclick="execute1ClickAck()">
        Acknowledge &amp; Confirm
      </button>
    </section>

    <!-- Success Screen (Replaces card on completion) -->
    <section class="liquid-card" id="ackSuccessSection" style="display:none; text-align:center; padding:30px 20px;">
      <div style="width:54px; height:54px; border-radius:50%; background:#059669; color:#fff; display:inline-flex; align-items:center; justify-content:center; font-size:26px; margin-bottom:12px;">✓</div>
      <h2 style="font-size:20px; font-weight:900; color:#064E3B;">Acknowledged Successfully</h2>
      <p style="font-size:13px; color:#047857; margin-top:4px;" id="successTimestamp">Recorded at —</p>
    </section>
  </div>

  <script>
    // Client-side initialization and sub-second Two-Phase call
    let targetIibId = "<?= (typeof iibId !== 'undefined' ? iibId : '') ?>";

    function execute1ClickAck() {
      const btn = document.getElementById('btnSubmitAck');
      btn.disabled = true;
      btn.innerText = "Securing Acknowledgement…";

      const lateReason = document.getElementById('lateReasonSelect').value;

      // Phase 1 Fast DB Write
      google.script.run
        .withSuccessHandler(function(res) {
          if (res && res.success) {
            // Optimistic UI Transition (< 20ms)
            document.getElementById('btnSubmitAck').parentElement.style.display = 'none';
            document.getElementById('ackSuccessSection').style.display = 'block';
            document.getElementById('successTimestamp').innerText = "Logged: " + new Date().toLocaleString('en-GB');

            // Phase 2 Async Background PDF Tasks (Fired without blocking user)
            setTimeout(function() {
              google.script.run.apiPostAcknowledgeTasks(targetIibId, res.lateStatus, lateReason);
            }, 50);
          } else {
            alert(res.message || "Acknowledgement failed. Please retry.");
            btn.disabled = false;
            btn.innerText = "Acknowledge & Confirm";
          }
        })
        .withFailureHandler(function(err) {
          alert("Network error: " + err.message);
          btn.disabled = false;
          btn.innerText = "Acknowledge & Confirm";
        })
        .apiAcknowledge(targetIibId, lateReason, null, null);
    }
  </script>
</body>
</html>
```
