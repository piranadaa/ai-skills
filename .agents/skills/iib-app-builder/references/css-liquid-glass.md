# Liquid Glass 2.0 Design System & Stylesheet

This reference provides the complete, production-verified **Liquid Glass 2.0 CSS stylesheet** matching the AirAsia corporate aesthetic (`Stylesheet.html`).

---

## 1. Design Tokens & Root Variables

```css
:root {
  /* Liquid Glass System Tokens */
  --air-red: #E31E24;
  --air-red-dark: #B30A0F;
  --bg: #F4F5F7;

  --glass: rgba(255, 255, 255, 0.58);
  --glass-strong: rgba(255, 255, 255, 0.72);
  --glass-border: rgba(255, 255, 255, 0.65);

  --text: #111827;
  --text-soft: #6B7280;

  --blur: 28px;
  --radius: 28px;

  --shadow:
    0 20px 60px rgba(17, 24, 39, 0.08),
    0 6px 18px rgba(17, 24, 39, 0.04),
    inset 0 1px rgba(255, 255, 255, 0.9);

  /* Primary Brand Colors */
  --red-deep: #8B0000;
  --red-bright: #E32636;
  --red-dark: #5C0000;
  --red-glow: rgba(139, 0, 0, 0.3);
  --gold-primary: #D4AF37;
  --gold-text-accessible: #8A6D1B;
  --gold-light: #F2D77C;
  --gold-pale: #F9F1E0;
  --gold-glow: rgba(212, 175, 55, 0.25);

  /* Status Colors */
  --color-green: #059669;
  --color-green-bg: #ECFDF5;
  --color-amber: #D97706;
  --color-amber-bg: #FFFBEB;
  --color-red: #DC2626;
  --color-red-bg: #FEF2F2;

  /* Surfaces & Grayscale */
  --cream: #FDFBF7;
  --white: #FFFFFF;
  --gray-50: #F9FAFB;
  --gray-100: #F3F4F6;
  --gray-200: #E5E7EB;
  --gray-300: #D1D5DB;
  --gray-400: #9CA3AF;
  --gray-500: #6B7280;
  --gray-600: #4B5563;
  --gray-700: #374151;
  --gray-800: #1F2937;
  --gray-900: #111827;

  /* Elevation / Radii */
  --radius-sm: 8px;
  --radius-md: 16px;
  --radius-lg: 24px;
  --radius-xl: 32px;
  --radius-full: 9999px;

  /* Z-Index Hierarchy */
  --z-sidebar: 100;
  --z-nav: 90;
  --z-modal: 1000;
  --z-toast: 2000;
  --z-loading: 3000;

  /* Typography Stacks */
  --font-sans: 'Inter', 'Prompt', system-ui, -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
  --font-display: 'Plus Jakarta Sans', 'Inter', 'Prompt', system-ui, sans-serif;
  --font-mono: 'JetBrains Mono', 'Fira Code', monospace;
}
```

---

## 2. Global Reset, Background & Ambient Orbs

```css
* {
  box-sizing: border-box;
  margin: 0;
  padding: 0;
}

body {
  font-family: var(--font-sans);
  background:
    radial-gradient(circle at 15% 10%, rgba(227, 30, 36, 0.12), transparent 35%),
    radial-gradient(circle at 90% 0%, rgba(255, 95, 95, 0.18), transparent 30%),
    radial-gradient(circle at 50% 100%, rgba(255, 255, 255, 0.65), transparent 45%),
    linear-gradient(180deg, #FCFCFD 0%, #EEF2F5 100%);
  background-attachment: fixed;
  color: var(--text);
  line-height: 1.6;
  -webkit-font-smoothing: antialiased;
  min-height: 100vh;
  display: flex;
  flex-direction: column;
}

/* Ambient Floating Background Orbs */
.ambient-orb {
  position: fixed;
  border-radius: 50%;
  pointer-events: none;
  z-index: 0;
  filter: blur(90px);
  will-change: transform;
}
.ambient-orb-top {
  width: 420px;
  height: 420px;
  top: -160px;
  right: -100px;
  background: radial-gradient(circle, rgba(227, 30, 36, 0.35), transparent 75%);
  animation: floatLiquidA 24s ease-in-out infinite alternate;
}
.ambient-orb-bottom {
  width: 480px;
  height: 480px;
  bottom: -180px;
  left: -140px;
  background: radial-gradient(circle, rgba(212, 175, 55, 0.22), transparent 70%);
  animation: floatLiquidB 28s ease-in-out infinite alternate;
}

@keyframes floatLiquidA {
  0% { transform: translate(0, 0) scale(1); }
  50% { transform: translate(-40px, 50px) scale(1.1); }
  100% { transform: translate(30px, 20px) scale(0.95); }
}
@keyframes floatLiquidB {
  0% { transform: translate(0, 0) scale(1); }
  50% { transform: translate(50px, -40px) scale(1.08); }
  100% { transform: translate(-25px, 35px) scale(1.02); }
}

/* Gold-accented Scrollbar */
::-webkit-scrollbar { width: 6px; height: 6px; }
::-webkit-scrollbar-track { background: var(--gray-100); border-radius: var(--radius-full); }
::-webkit-scrollbar-thumb { background: var(--gold-primary); border-radius: var(--radius-full); }
::-webkit-scrollbar-thumb:hover { background: var(--red-deep); }
```

---

## 3. Floating Glass Navbar & Collapsible Sidebar

```css
/* Floating Glass Navbar */
.navbar {
  position: sticky;
  top: 16px;
  margin: 16px 16px 0 16px;
  padding: 12px 28px;
  display: flex;
  justify-content: space-between;
  align-items: center;
  z-index: var(--z-nav);
  background: var(--glass);
  backdrop-filter: blur(var(--blur)) saturate(180%);
  -webkit-backdrop-filter: blur(var(--blur)) saturate(180%);
  border: 1px solid var(--glass-border);
  border-radius: 32px;
  box-shadow: var(--shadow);
}

.logo-wrapper {
  display: flex;
  align-items: center;
  gap: 14px;
}
.airasia-app-icon-badge {
  width: 44px;
  height: 44px;
  background: #fff;
  border-radius: 14px;
  display: flex;
  align-items: center;
  justify-content: center;
  box-shadow: 0 4px 12px rgba(227, 30, 36, 0.2);
}
.airasia-nav-logo { width: 34px; height: 34px; }
.brand-title { font-family: var(--font-display); font-size: 15px; font-weight: 900; letter-spacing: 0.8px; color: var(--red-deep); }
.brand-subtitle { font-size: 11px; font-weight: 600; color: var(--text-soft); }

.nav-right { display: flex; align-items: center; gap: 12px; }
.station-chip {
  display: flex; align-items: center; gap: 6px; padding: 6px 14px;
  background: rgba(227, 30, 36, 0.08); border: 1px solid rgba(227, 30, 36, 0.2);
  border-radius: var(--radius-full); font-size: 12px; font-weight: 800; color: var(--air-red);
}
.user-chip {
  display: flex; align-items: center; gap: 10px; padding: 5px 14px 5px 6px;
  background: var(--white); border: 1px solid var(--gray-200);
  border-radius: var(--radius-full); box-shadow: 0 2px 6px rgba(0,0,0,0.04);
}
.user-avatar {
  width: 32px; height: 32px; border-radius: 50%;
  background: linear-gradient(135deg, #090D16 0%, #B10A10 55%, #E31E24 100%);
  color: #fff; font-weight: 800; font-size: 13px; display: flex; align-items: center; justify-content: center;
}
.user-email { font-size: 12px; font-weight: 700; max-width: 160px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.user-role { font-size: 10px; font-weight: 600; color: var(--text-soft); }

/* Layout Grid */
.app-layout {
  display: flex;
  margin: 16px;
  gap: 16px;
  flex: 1;
  position: relative;
  z-index: 1;
}

/* Sidebar */
.sidebar {
  width: 240px;
  flex-shrink: 0;
  background: var(--glass);
  backdrop-filter: blur(var(--blur));
  -webkit-backdrop-filter: blur(var(--blur));
  border: 1px solid var(--glass-border);
  border-radius: var(--radius);
  padding: 16px 12px;
  box-shadow: var(--shadow);
  height: fit-content;
}
.nav-links { list-style: none; display: flex; flex-direction: column; gap: 6px; }
.nav-item {
  display: flex; align-items: center; gap: 12px; padding: 12px 16px;
  border-radius: var(--radius-md); font-size: 13.5px; font-weight: 700;
  color: var(--gray-700); cursor: pointer; transition: all 0.2s ease;
}
.nav-item:hover { background: rgba(227, 30, 36, 0.06); color: var(--air-red); }
.nav-item.active {
  background: linear-gradient(135deg, rgba(227, 30, 36, 0.12) 0%, rgba(139, 0, 0, 0.16) 100%);
  color: var(--red-deep); border-left: 4px solid var(--air-red); font-weight: 800;
}
.badge-pending {
  margin-left: auto; background: var(--color-amber); color: #fff;
  font-size: 11px; font-weight: 800; padding: 2px 8px; border-radius: var(--radius-full);
}

.content-stage { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 16px; }
```

---

## 4. 4-Card Unified KPI Metrics Grid

```css
.kpi-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
  gap: 14px;
}

.kpi-card {
  background: var(--glass);
  backdrop-filter: blur(var(--blur));
  -webkit-backdrop-filter: blur(var(--blur));
  border: 1px solid var(--glass-border);
  border-radius: var(--radius-md);
  padding: 18px 20px;
  display: flex;
  align-items: center;
  gap: 16px;
  box-shadow: var(--shadow);
  transition: transform 0.2s ease, box-shadow 0.2s ease;
}
.kpi-card:hover {
  transform: translateY(-2px);
  box-shadow: 0 25px 70px rgba(17, 24, 39, 0.12);
}

.kpi-icon {
  width: 48px;
  height: 48px;
  border-radius: 14px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 20px;
}
.icon-red { background: rgba(227, 30, 36, 0.12); color: var(--air-red); }
.icon-amber { background: rgba(217, 119, 6, 0.12); color: var(--color-amber); }
.icon-green { background: rgba(5, 150, 105, 0.12); color: var(--color-green); }
.icon-gold { background: rgba(212, 175, 55, 0.18); color: var(--gold-text-accessible); }

.kpi-value { font-family: var(--font-display); font-size: 26px; font-weight: 900; color: var(--text); line-height: 1.1; }
.kpi-label { font-size: 12px; font-weight: 600; color: var(--text-soft); margin-top: 2px; }
```

---

## 5. Table Cards & Status Badges

```css
.table-card {
  background: var(--glass);
  backdrop-filter: blur(var(--blur));
  -webkit-backdrop-filter: blur(var(--blur));
  border: 1px solid var(--glass-border);
  border-radius: var(--radius-lg);
  padding: 6px;
  box-shadow: var(--shadow);
  overflow-x: auto;
}

.data-table {
  width: 100%;
  border-collapse: separate;
  border-spacing: 0;
  font-size: 13.5px;
}

.data-table th {
  padding: 14px 18px;
  background: rgba(248, 250, 252, 0.85);
  font-weight: 800;
  color: var(--gray-700);
  text-align: left;
  border-bottom: 2px solid var(--gray-200);
  white-space: nowrap;
}
.data-table th:first-child { border-top-left-radius: var(--radius-md); }
.data-table th:last-child { border-top-right-radius: var(--radius-md); }

.data-table td {
  padding: 14px 18px;
  border-bottom: 1px solid rgba(229, 231, 235, 0.6);
  color: var(--text);
  vertical-align: middle;
}
.data-table tbody tr:hover td {
  background: rgba(255, 255, 255, 0.95);
}

/* Status Badges */
.status-pill {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  padding: 4px 12px;
  border-radius: var(--radius-full);
  font-size: 11.5px;
  font-weight: 800;
  letter-spacing: 0.2px;
}
.status-pill.pending { background: var(--color-amber-bg); color: var(--color-amber); border: 1px solid rgba(217, 119, 6, 0.3); }
.status-pill.acknowledged { background: var(--color-green-bg); color: var(--color-green); border: 1px solid rgba(5, 150, 105, 0.3); }
.status-pill.late { background: var(--color-red-bg); color: var(--color-red); border: 1px solid rgba(220, 38, 38, 0.3); }
.status-pill.completed { background: #ECFDF5; color: #047857; border: 1px solid #10B981; }
.status-pill.overdue { background: #FEF2F2; color: #991B1B; border: 1px solid #DC2626; }
```

---

## 6. Custom Liquid Glass Popover Dropdowns

```css
.aa-lg-select-native-hidden { display: none !important; }

.aa-lg-select-wrap {
  position: relative;
  display: inline-block;
}
.aa-lg-select-wrap.full-width-select {
  width: 100%;
}

.aa-lg-select-trigger {
  width: 100%;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 10px 14px;
  background: rgba(255, 255, 255, 0.92);
  border: 1.5px solid rgba(15, 23, 42, 0.15);
  border-radius: var(--radius-sm);
  font-family: inherit;
  font-size: 13.5px;
  font-weight: 700;
  color: var(--text);
  cursor: pointer;
  box-shadow: 0 2px 6px rgba(0, 0, 0, 0.04);
  transition: all 0.2s ease;
}
.aa-lg-select-trigger:hover {
  border-color: var(--air-red);
  background: #FFFFFF;
}

.aa-lg-select-menu {
  position: fixed;
  z-index: 99999;
  display: none;
  flex-direction: column;
  max-height: 280px;
  overflow-y: auto;
  background: rgba(255, 255, 255, 0.96);
  backdrop-filter: blur(28px);
  -webkit-backdrop-filter: blur(28px);
  border: 1.5px solid rgba(15, 23, 42, 0.16);
  border-radius: var(--radius-md);
  box-shadow: 0 16px 40px rgba(17, 24, 39, 0.15);
  padding: 6px;
}
.aa-lg-select-menu.open { display: flex; }

.aa-lg-select-option {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 9px 12px;
  border-radius: 8px;
  font-size: 13px;
  font-weight: 600;
  color: var(--text);
  cursor: pointer;
  transition: background 0.15s ease;
}
.aa-lg-select-option:hover {
  background: rgba(227, 30, 36, 0.08);
  color: var(--red-deep);
}
.aa-lg-select-option.selected {
  background: rgba(227, 30, 36, 0.14);
  color: var(--red-deep);
  font-weight: 800;
}
.opt-check { display: none; }
.aa-lg-select-option.selected .opt-check { display: inline-block; color: var(--air-red); }
```

---

## 7. Responsive Media Queries

```css
@media (max-width: 900px) {
  .app-layout { flex-direction: column; }
  .sidebar { width: 100%; }
  .nav-links { flex-direction: row; flex-wrap: wrap; }
  .nav-item { flex: 1 1 calc(50% - 6px); justify-content: center; }
}

@media (max-width: 640px) {
  .navbar { margin: 8px 8px 0; padding: 10px 14px; border-radius: 20px; }
  .app-layout { margin: 8px; }
  .user-meta { display: none; }
  .brand-subtitle { display: none; }
  .nav-item { flex: 1 1 100%; }
  .kpi-grid { grid-template-columns: 1fr; }
}
```
