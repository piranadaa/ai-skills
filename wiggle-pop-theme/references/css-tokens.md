# CSS Tokens & Glossy Surface Rules Reference

## 1. Scene Visibility & Shared Glossy Pop Surfaces

```css
.pop-scene-backdrop,
.pop-scene-svg,
.hero-mascot-pop {
  display: none;
}

body.theme-poprainbow .liquid-canvas-bg,
body.theme-stickeryellow .liquid-canvas-bg,
body.theme-poppink .liquid-canvas-bg,
body.theme-cobaltsky .liquid-canvas-bg {
  display: none !important;
}

body.theme-poprainbow .pop-scene-backdrop,
body.theme-stickeryellow .pop-scene-backdrop,
body.theme-poppink .pop-scene-backdrop,
body.theme-cobaltsky .pop-scene-backdrop {
  display: block !important;
  position: fixed;
  inset: 0;
  width: 100vw;
  height: 100vh;
  z-index: -1;
  pointer-events: none;
  overflow: hidden;
}

.pop-scene-svg { width: 100%; height: 100%; object-fit: cover; }

body.theme-poprainbow .pop-scene-poprainbow,
body.theme-stickeryellow .pop-scene-stickeryellow,
body.theme-poppink .pop-scene-poppink,
body.theme-cobaltsky .pop-scene-cobaltsky {
  display: block !important;
}

body.theme-poprainbow .hero-mascot-default,
body.theme-stickeryellow .hero-mascot-default,
body.theme-poppink .hero-mascot-default,
body.theme-cobaltsky .hero-mascot-default { display: none !important; }

body.theme-poprainbow .hero-mascot-pop,
body.theme-stickeryellow .hero-mascot-pop,
body.theme-poppink .hero-mascot-pop,
body.theme-cobaltsky .hero-mascot-pop { display: block !important; }

/* Glossy Translucent White Cards (Soft Pastel Borders, Diffused Shadows) */
body.theme-poprainbow .form-container,
body.theme-stickeryellow .form-container,
body.theme-poppink .form-container,
body.theme-cobaltsky .form-container {
  background-color: rgba(255, 255, 255, 0.94) !important;
  border: 2px solid rgba(255, 255, 255, 0.96) !important;
  box-shadow: 0 18px 46px -8px var(--pop-rim-shadow, rgba(15, 23, 42, 0.22)), inset 0 2px 2px #ffffff !important;
}

body.theme-poprainbow .bento-card,
body.theme-stickeryellow .bento-card,
body.theme-poppink .bento-card,
body.theme-cobaltsky .bento-card {
  border: 1.8px solid rgba(226, 232, 240, 0.95) !important;
  box-shadow: 0 8px 22px -6px var(--pop-card-drop, rgba(0, 149, 232, 0.16)), 0 2px 6px rgba(15, 23, 42, 0.05) !important;
}

body.theme-poprainbow .bento-card:hover,
body.theme-stickeryellow .bento-card:hover,
body.theme-poppink .bento-card:hover,
body.theme-cobaltsky .bento-card:hover {
  transform: translateY(-5px) scale(1.015) !important;
  border-color: var(--accent, #0095e8) !important;
  box-shadow: 0 16px 34px -6px var(--pop-rim-shadow, rgba(0, 149, 232, 0.28)) !important;
}

body.theme-poprainbow .bento-top-bar,
body.theme-stickeryellow .bento-top-bar,
body.theme-poppink .bento-top-bar,
body.theme-cobaltsky .bento-top-bar {
  height: 5.5px !important;
  background: linear-gradient(90deg, #ec1c24 0%, #f58220 24%, #fad201 48%, #009944 74%, #004ea2 100%) !important;
}
```

---

## 2. Per-Theme CSS Variables

```css
/* poprainbow */
body[data-theme="poprainbow"], body.theme-poprainbow {
  --bg: #0095e8;
  --ink: #0f172a;
  --muted: #475569;
  --accent: #1552b0;
  --accent2: #ff3b6b;
  --pop-rim-shadow: rgba(21, 82, 176, 0.24);
  --pop-card-drop: rgba(0, 149, 217, 0.18);
  --bento-bg: linear-gradient(180deg, #ffffff 0%, #f0f9ff 100%);
  --bento-border: #bae6fd;
  --bento-pill-bg: #fef9c3;
  --bento-pill-text: #854d0e;
  --bento-pill-border: #fde047;
  background: #0095e8 !important;
}

/* stickeryellow */
body[data-theme="stickeryellow"], body.theme-stickeryellow {
  --bg: #f7bc00;
  --ink: #1e1b4b;
  --muted: #52525b;
  --accent: #1552b0;
  --accent2: #ff3b7f;
  --pop-rim-shadow: rgba(21, 82, 176, 0.24);
  --pop-card-drop: rgba(21, 82, 176, 0.16);
  --bento-bg: linear-gradient(180deg, #ffffff 0%, #fefce8 100%);
  --bento-border: #fde047;
  --bento-pill-bg: #dbeafe;
  --bento-pill-text: #1e3a8a;
  --bento-pill-border: #93c5fd;
  background: #f7bc00 !important;
}

/* poppink */
body[data-theme="poppink"], body.theme-poppink {
  --bg: #ff3b6b;
  --ink: #1e1b4b;
  --muted: #64748b;
  --accent: #db2777;
  --accent2: #8b5cf6;
  --pop-rim-shadow: rgba(131, 24, 67, 0.28);
  --pop-card-drop: rgba(219, 39, 119, 0.2);
  --bento-bg: linear-gradient(180deg, #ffffff 0%, #fff5f9 100%);
  --bento-border: #fbcfe8;
  --bento-pill-bg: #fce7f3;
  --bento-pill-text: #be185d;
  --bento-pill-border: #f9a8d4;
  background: #ff3b6b !important;
}

/* cobaltsky */
body[data-theme="cobaltsky"], body.theme-cobaltsky {
  --bg: #0e4ba5;
  --ink: #0f172a;
  --muted: #475569;
  --accent: #1552b0;
  --accent2: #f59e0b;
  --pop-rim-shadow: rgba(2, 6, 23, 0.34);
  --pop-card-drop: rgba(21, 82, 176, 0.22);
  --bento-bg: linear-gradient(180deg, #ffffff 0%, #f0f7ff 100%);
  --bento-border: #bfdbfe;
  --bento-pill-bg: #fef08a;
  --bento-pill-text: #0f172a;
  --bento-pill-border: #fde047;
  background: #0e4ba5 !important;
}
```

---

## 3. Inner Form Chrome, Ribbons & Theme-Matched Controls

Keep the top rainbow bar and Daisy ribbon hidden by default, then enable and tint them (plus inner nav pills, banners, active selection cards, focus rings, and CTAs) per active Pop palette:

```css
.pop-container-top-rainbow,
.pop-form-ribbon { display: none; }

body.theme-poprainbow .pop-container-top-rainbow,
body.theme-stickeryellow .pop-container-top-rainbow,
body.theme-poppink .pop-container-top-rainbow,
body.theme-cobaltsky .pop-container-top-rainbow {
  display: block !important;
  position: absolute; top: 0; left: 0; right: 0; height: 6px;
  border-radius: 26px 26px 0 0;
  background: linear-gradient(90deg, #ec1c24 0%, #f58220 20%, #fad201 42%, #65b32e 65%, #0095e8 84%, #ff3b6b 100%);
  pointer-events: none; z-index: 5;
}

body.theme-poprainbow .pop-form-ribbon,
body.theme-stickeryellow .pop-form-ribbon,
body.theme-poppink .pop-form-ribbon,
body.theme-cobaltsky .pop-form-ribbon {
  display: block !important;
  width: 100%; height: 46px; border-radius: 16px; overflow: hidden;
  margin-bottom: 12px; border: 2px solid #ffffff;
  box-shadow: 0 6px 16px rgba(15, 23, 42, 0.08);
}
.pop-form-ribbon-svg { width: 100%; height: 100%; display: block; }

/* Per-Theme Ribbon & Wave + Primary Accent Tokens */
body.theme-poprainbow .pop-form-ribbon { background: #0095e8 !important; }
body.theme-poprainbow .pop-ribbon-wave { fill: #65b32e; stroke: #ffffff; stroke-width: 3.5; }
/* Active Card & Primary Action: #0095e8 -> #004ea2, Banner: #f0f9ff -> #fef9c3 (border #7dd3fc) */

body.theme-stickeryellow .pop-form-ribbon { background: #f7bc00 !important; }
body.theme-stickeryellow .pop-ribbon-wave { fill: #f59e0b; stroke: #ffffff; stroke-width: 3.5; }
/* Active Card & Primary Action: #0095e8 -> #1552b0, Banner: #fef9c3 -> #fffbeb (border #f59e0b) */

body.theme-poppink .pop-form-ribbon { background: #ff3b6b !important; }
body.theme-poppink .pop-ribbon-wave { fill: #fb7185; stroke: #ffffff; stroke-width: 3.5; }
/* Active Card & Primary Action: #ff3b6b -> #db2777, Banner: #fdf2f8 -> #fff1f5 (border #f9a8d4) */

body.theme-cobaltsky .pop-form-ribbon { background: #0e4ba5 !important; }
body.theme-cobaltsky .pop-ribbon-wave { fill: #0095e8; stroke: #ffffff; stroke-width: 3.5; }
/* Active Card & Primary Action: #0e4ba5 -> #0095e8, Banner: #eff6ff -> #fef9c3 (border #93c5fd) */
```

Apply `!important` overrides to inner elements with inline backgrounds (mode banners, toolbar strips, AI/API cards, quick buttons, active flight/item cards, top nav pills, and `input/select/textarea:focus`) so no generic blue/lavender chrome leaks inside Pop themes.
