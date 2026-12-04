# Frontend JavaScript Application Core

This reference contains the complete client-side architecture, state machine, and utility functions matching `JavaScript.html`.

---

## 1. Global State & Initialization Core

```javascript
// Application State Registry
let allData = {
  acks: [],
  iibs: [],
  staff: [],
  history: []
};

let currentUserEmail = '';
let currentUserName = '';
let currentUserRole = 'STAFF';
let currentUserStation = 'DMK';

/**
 * Bootstrap Single-Page Application
 * Fetches all initial bundles in a single round-trip RPC to minimize latency.
 */
function initPortal() {
  showLoading(true, "Connecting to AirAsia Operations Network…");

  runWithSmartRetry(
    function(runner) { runner.getInitialPortalBundle(); },
    function(response) {
      showLoading(false);
      if (!response || !response.success) {
        showToast(response ? response.message : "Initialization failed", "error");
        return;
      }

      // Store User Context
      currentUserEmail = response.user.email;
      currentUserName = response.user.name;
      currentUserRole = response.user.role;
      currentUserStation = response.user.station;

      // Update Navigation Bar User Identity
      document.getElementById('navUserEmail').textContent = currentUserEmail;
      document.getElementById('navUserRole').textContent = currentUserRole;
      document.getElementById('navStationName').textContent = currentUserStation;
      document.getElementById('navAvatar').textContent = (currentUserName || currentUserEmail).charAt(0).toUpperCase();

      // Show/Hide Role-Gated Elements
      if (currentUserRole === 'Superadmin' || currentUserRole === 'Admin') {
        document.querySelectorAll('.admin-only').forEach(el => el.style.display = '');
        document.getElementById('btnOpenNewIibModal').style.display = 'inline-flex';
      }
      if (currentUserRole === 'Superadmin') {
        document.querySelectorAll('.superadmin-only').forEach(el => el.style.display = '');
      }

      // Ingest Data
      allData.iibs = response.iibs || [];
      allData.acks = response.acks || [];
      allData.staff = response.staff || [];

      // Render Dashboard Views
      renderKpis();
      renderHomeMyTasks();
      renderAllBulletinsTable();
      if (currentUserRole === 'Superadmin' || currentUserRole === 'Admin') {
        renderAdminComplianceTable();
        renderStaffDirectoryTable();
      }

      // Start Live 1-Second SLA Countdown Ticker
      startCountdownTicker();
    },
    function(err) {
      showLoading(false);
      showToast("Fatal error loading portal: " + err.message, "error");
    }
  );
}

document.addEventListener('DOMContentLoaded', function() {
  initLiquidGlassDropdowns();
  initPortal();
});
```

---

## 2. Smart Exponential Backoff with Random Jitter (`runWithSmartRetry`)

Handles Google Apps Script concurrency limits, `LockService` contention, and transient network hiccups.

```javascript
/**
 * Executes a GAS function with 5-attempt exponential backoff + random jitter (±30%).
 * Retries on LockService timeout or high concurrency responses.
 */
function runWithSmartRetry(invokeGasFn, onSuccess, onFinalFailure, retryDelaysMs) {
  const baseDelays = Array.isArray(retryDelaysMs) ? retryDelaysMs : [800, 1500, 2500, 4000, 6000];

  function jitter(ms) {
    return Math.round(ms * (0.7 + Math.random() * 0.6));
  }

  function attempt(idx) {
    const onSuccessHandler = function(rawRes) {
      let res = rawRes;
      if (typeof rawRes === 'string') {
        try { res = JSON.parse(rawRes); } catch(e) {}
      }
      if (res && res.success) {
        onSuccess(res);
        return;
      }
      const msg = (res && res.message) ? String(res.message) : '';
      const isRetryable = (res && res.retryable === true) ||
        /LockService|system is busy|tryLock|waitLock|timeout|busy|Service invoked too many times/i.test(msg);

      if (isRetryable && idx < baseDelays.length) {
        const nextIdx = idx + 1;
        const waitMs = jitter(baseDelays[idx]);
        showToast(`Server busy, retrying automatically (${nextIdx}/${baseDelays.length})…`, 'info');
        setTimeout(function() { attempt(nextIdx); }, waitMs);
        return;
      }
      onSuccess(res);
    };

    const onFailureHandler = function(err) {
      if (idx < baseDelays.length) {
        const nextIdx = idx + 1;
        const waitMs = jitter(baseDelays[idx]);
        showToast(`Network interrupted, retrying (${nextIdx}/${baseDelays.length})…`, 'info');
        setTimeout(function() { attempt(nextIdx); }, waitMs);
        return;
      }
      onFinalFailure(err);
    };

    const runner = google.script.run
      .withSuccessHandler(onSuccessHandler)
      .withFailureHandler(onFailureHandler);
    invokeGasFn(runner);
  }

  attempt(0);
}
```

---

## 3. Custom Liquid Glass Popover Dropdown Engine (`initLiquidGlassDropdowns`)

Intercepts standard native `<select>` tags and injects accessible, high-performance Liquid Glass popovers with boundary flipping.

```javascript
let activeLiquidSelectWrap = null;
let activeLiquidSelectMenu = null;

function enhanceSelectWithLiquidGlass(sel) {
  if (!sel || sel._aaEnhanced || sel.multiple || (sel.size && sel.size > 1)) return;
  sel._aaEnhanced = true;

  const wrap = document.createElement('div');
  wrap.className = 'aa-lg-select-wrap';
  if (sel.style.width === '100%' || sel.classList.contains('form-control')) {
    wrap.classList.add('full-width-select');
  }

  const trigger = document.createElement('button');
  trigger.type = 'button';
  trigger.className = 'aa-lg-select-trigger';

  const labelSpan = document.createElement('span');
  labelSpan.className = 'aa-lg-select-label';

  const arrowSpan = document.createElement('span');
  arrowSpan.className = 'aa-lg-select-arrow';
  arrowSpan.innerHTML = '<i class="fa-solid fa-chevron-down"></i>';

  trigger.appendChild(labelSpan);
  trigger.appendChild(arrowSpan);

  const menu = document.createElement('div');
  menu.className = 'aa-lg-select-menu';
  document.body.appendChild(menu);

  sel.parentNode.insertBefore(wrap, sel);
  wrap.appendChild(sel);
  wrap.appendChild(trigger);
  sel.classList.add('aa-lg-select-native-hidden');

  sel._aaWrap = wrap;
  sel._aaTrigger = trigger;
  sel._aaTriggerLabel = labelSpan;
  sel._aaMenu = menu;

  trigger.addEventListener('click', function(ev) {
    ev.stopPropagation();
    openLiquidGlassSelectMenu(sel);
  });

  sel.addEventListener('change', function() {
    syncLiquidGlassSelect(sel);
  });

  // Watch programmatic changes
  const proto = HTMLSelectElement.prototype;
  const valDesc = Object.getOwnPropertyDescriptor(proto, 'value');
  if (valDesc && valDesc.set) {
    Object.defineProperty(sel, 'value', {
      configurable: true,
      get: function() { return valDesc.get.call(this); },
      set: function(v) {
        valDesc.set.call(this, v);
        syncLiquidGlassSelect(this);
      }
    });
  }

  syncLiquidGlassSelect(sel);
}

function openLiquidGlassSelectMenu(sel) {
  closeAllLiquidGlassSelects();
  const wrap = sel._aaWrap;
  const trigger = sel._aaTrigger;
  const menu = sel._aaMenu;
  if (!wrap || !trigger || !menu) return;

  menu.innerHTML = '';
  Array.from(sel.options).forEach(function(opt, idx) {
    const isSelected = (idx === sel.selectedIndex);
    const item = document.createElement('div');
    item.className = 'aa-lg-select-option' + (isSelected ? ' selected' : '');
    item.innerHTML = `<span>${opt.textContent}</span><i class="fa-solid fa-check opt-check"></i>`;
    item.addEventListener('click', function(ev) {
      ev.stopPropagation();
      sel.selectedIndex = idx;
      sel.value = opt.value;
      syncLiquidGlassSelect(sel);
      closeAllLiquidGlassSelects();
      sel.dispatchEvent(new Event('change', { bubbles: true }));
    });
    menu.appendChild(item);
  });

  wrap.classList.add('open');
  menu.classList.add('open');
  activeLiquidSelectWrap = wrap;
  activeLiquidSelectMenu = menu;

  // Viewport Boundary Calculation & Flipping
  const rect = trigger.getBoundingClientRect();
  const minW = Math.max(rect.width, 160);
  menu.style.minWidth = minW + 'px';

  const menuHeight = Math.min(menu.scrollHeight || 220, 280);
  const spaceBelow = window.innerHeight - rect.bottom - 12;
  let topPos = rect.bottom + 6;
  if (spaceBelow < menuHeight && rect.top > menuHeight) {
    topPos = rect.top - menuHeight - 6; // Flip upwards
  }
  let leftPos = Math.min(rect.left, window.innerWidth - minW - 12);
  menu.style.top = Math.max(8, topPos) + 'px';
  menu.style.left = Math.max(12, leftPos) + 'px';
}

function syncLiquidGlassSelect(sel) {
  if (!sel || !sel._aaTriggerLabel) return;
  const selectedOpt = sel.options[sel.selectedIndex];
  sel._aaTriggerLabel.textContent = selectedOpt ? selectedOpt.textContent : 'Select…';
}

function closeAllLiquidGlassSelects() {
  if (activeLiquidSelectWrap) activeLiquidSelectWrap.classList.remove('open');
  if (activeLiquidSelectMenu) activeLiquidSelectMenu.classList.remove('open');
  activeLiquidSelectWrap = null;
  activeLiquidSelectMenu = null;
}

function initLiquidGlassDropdowns() {
  document.querySelectorAll('select').forEach(enhanceSelectWithLiquidGlass);
  document.addEventListener('click', closeAllLiquidGlassSelects);
  window.addEventListener('resize', closeAllLiquidGlassSelects);
  window.addEventListener('scroll', function(ev) {
    if (activeLiquidSelectMenu && ev.target === activeLiquidSelectMenu) return;
    closeAllLiquidGlassSelects();
  }, true);
}
```

---

## 4. Live 5-Day SLA Countdown Engine

```javascript
/**
 * 5-Day SLA Calculator: Issued Date = Day 1; Deadline is Day 5 @ 23:59:59 Asia/Bangkok
 */
function calculateTimeRemaining(issuedDateStr) {
  const parts = String(issuedDateStr).split(/[-/]/);
  const issued = new Date(parts[0], parts[1] - 1, parts[2]);

  // Cutoff = IssuedDate + 4 calendar days @ 23:59:59
  const deadline = new Date(issued.getFullYear(), issued.getMonth(), issued.getDate() + 4, 23, 59, 59);
  const now = new Date();
  const diffMs = deadline - now;

  if (diffMs <= 0) {
    return { isExpired: true, days: 0, hours: 0, mins: 0, secs: 0 };
  }

  const secs = Math.floor((diffMs / 1000) % 60);
  const mins = Math.floor((diffMs / (1000 * 60)) % 60);
  const hours = Math.floor((diffMs / (1000 * 60 * 60)) % 24);
  const days = Math.floor(diffMs / (1000 * 60 * 60 * 24));

  return { isExpired: false, days, hours, mins, secs, diffMs };
}

function startCountdownTicker() {
  setInterval(function() {
    document.querySelectorAll('[data-countdown-issued]').forEach(function(el) {
      const issued = el.getAttribute('data-countdown-issued');
      const time = calculateTimeRemaining(issued);
      if (time.isExpired) {
        el.innerHTML = '<span class="status-pill overdue">SLA Elapsed</span>';
      } else {
        el.innerHTML = `<span class="countdown-digits">${time.days}d ${time.hours}h ${time.mins}m ${time.secs}s</span>`;
      }
    });
  }, 1000);
}
```

---

## 5. Sub-Second Optimistic Acknowledgement Handler

```javascript
/**
 * Executes Two-Phase Acknowledge from the Main Portal
 */
function handleAcknowledgeClick(iibId) {
  showLoading(true, "Securing acknowledgement…");

  runWithSmartRetry(
    function(runner) { runner.apiAcknowledge(iibId, '', currentUserStation, ''); },
    function(res) {
      showLoading(false);
      if (res && res.success) {
        // Optimistic UI state transition
        const ackRecord = allData.acks.find(a => a.IIBID === iibId && a.UserEmail === currentUserEmail);
        if (ackRecord) {
          ackRecord.AckStatus = 'Acknowledged';
          ackRecord.AckDate = new Date().toISOString();
        }

        renderHomeMyTasks();
        renderKpis();
        showToast("Bulletin acknowledged successfully!", "success");

        // Fire Phase 2 Async in background without blocking UI
        setTimeout(function() {
          google.script.run.apiPostAcknowledgeTasks(iibId, res.lateStatus, '');
        }, 50);
      } else {
        showToast(res.message || "Failed to record acknowledgement.", "error");
      }
    },
    function(err) {
      showLoading(false);
      showToast("Error: " + err.message, "error");
    }
  );
}
```
