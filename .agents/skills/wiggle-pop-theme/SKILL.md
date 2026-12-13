---
name: wiggle-pop-theme
description: >-
  Wiggle Pop & Smiley Daisy visual theme system (4 vivid pop-art palettes, stroke-free 6-petal smiley daisy SVG illustrations, concentric rainbow hearts, glossy pastel-bordered cards, and matching Google Sheets header/banding palettes). Use when styling web apps, dashboards, forms, GAS UIs, or Google Sheets in this retro pop rainbow smiley-daisy aesthetic.
---

# Wiggle Pop & Smiley Daisy Theme System

Reusable visual design system featuring vivid flat pop-art scenes (`#0095E8` sky, `#65B32E` meadow, `#F7BC00` mustard, `#FF3B6B` hot coral-pink, `#0E4BA5` royal cobalt), seamless stroke-free **6-petal Smiley Daisies**, **5-band Rainbows**, and glossy white cards with soft pastel borders.

---

## 1. Visual Rules (Follow Every Rule)

1. **Seamless 6-Petal Daisy (`#wigglePetalShape`)**: Render petals as one continuous Bézier `<path>` in pure `#FFFFFF` with a subtle offset shadow (`rgba(15, 23, 42, 0.14)` or `#FAD201` on meadow green) and a golden `#FFD200` face (`rx="2.6" ry="5.4"` eyes + smooth U-smile). Never draw petals from overlapping circles or thick black strokes.
2. **Flat 5-Band Rainbow**: Layer `#EC1C24` -> `#F58220` -> `#FAD201` -> `#009944` -> `#004EA2` (or `#1D4ED8`) cleanly without heavy outer ink borders (except optional thin hairline `#18181B` on the mustard sticker arch).
3. **Glossy Airy Surfaces**: Keep form containers, cards, pills, tabs, and art boxes snow-white (`rgba(255, 255, 255, 0.94–0.98)`) with soft pastel theme-matched borders (`1.5px–2px solid #bae6fd / #fde047 / #fbcfe8 / #bfdbfe`) and diffused shadows — avoid harsh black comic borders around UI containers.
4. **Pure SVG Transform Positioning**: Position `<use href="#..."/>` symbols solely via `transform="translate(x, y) scale(s) rotate(a)"`; never combine `x`/`y` attributes with `scale(...)`.
5. **Theme Isolation**: Keep `#popSceneBackdrop`, `.hero-mascot-pop`, `.pop-container-top-rainbow`, and `.pop-form-ribbon` hidden (`display: none`) unless `data-theme` / `body.theme-*` matches one of the 4 Pop theme keys.
6. **Consistent Inner Chrome**: Do not leave landing scenes vibrant while inner form views stay generic purple/slate. Add `.pop-container-top-rainbow` + `.pop-form-ribbon` inside sub-view containers and override inline banners, tool cards, active cards, back/pill buttons, inputs, and CTA gradients per active Pop palette.

---

## 2. Theme Variants & Color Matrix

| Theme Key | Scene Concept | Background | Rainbow / Accent Colors | Card / Pill Border |
| :--- | :--- | :--- | :--- | :--- |
| `poprainbow` | Sky + Meadow Hill + Rainbow Arch + Meadow Daisies | `#0095E8` sky / `#65B32E` hill | `#EC1C24`, `#F58220`, `#FAD201`, `#009944`, `#004EA2` | `#BAE6FD` / `#FDE047` |
| `stickeryellow` | Mustard Yellow + Rainbow Smiley Arch + Pop Stickers | `#F7BC00` | `#EC1C24`, `#F58220`, `#FAD201`, `#009944`, `#004EA2` | `#FDE047` / `#93C5FD` |
| `poppink` | Hot Coral Pink + Concentric Rainbow Heart + Smiley Daisies | `#FF3B6B` | `#0072BC`, `#009A49`, `#FFCC00`, `#F36F21`, `#E61E2A` | `#FBCFE8` / `#F9A8D4` |
| `cobaltsky` | Deep Cobalt Sky + Corner Rainbow Arc + Gold/White Stars | `#0E4BA5` | `#EC1C24`, `#F58220`, `#FAD201`, `#009944`, `#1D4ED8` | `#BFDBFE` / `#FDE047` |

---

## 3. Implementation Procedure

1. **Inject Shared SVG Symbols, Backdrops & Inner Ribbons**: Read [references/svg-scenes.md](./references/svg-scenes.md) and embed the `<defs>` symbol library, `#popSceneBackdrop` (`z-index: -1; pointer-events: none`), hero/clock daisy icons, plus `.pop-container-top-rainbow` and `.pop-form-ribbon` inside inner view containers.
2. **Apply CSS Tokens & Inner Form Surfaces**: Read [references/css-tokens.md](./references/css-tokens.md) and add theme selectors (`body[data-theme="..."], body.theme-...`), `.bento-*-art-box` pastel cards, and per-theme inner form overrides (top nav pills, banners, scanner/tool boxes, active selection cards, focus rings, and CTAs).
3. **Wire Theme Switcher & FOUC Guard**:
   - Set `document.documentElement.setAttribute('data-theme', key)` + `className = 'theme-' + key` and persist in `localStorage`.
   - Swap dynamic badge icons (e.g., clock icon `<svg viewBox="-56 -56 112 112"><use href="#wiggleSmileyDaisy"/></svg>`) when any of the 4 Pop themes is active.
4. **Optional — Sync Google Sheets Tab & Header Colors**: If the project creates Google Sheets tabs via Apps Script, read [references/gsheet-theme-helper.md](./references/gsheet-theme-helper.md) to apply matching tab colors, 8-column rainbow headers (for `poprainbow`), pastel alternating rows, and highlighted `TOTAL` rows while preserving formulas.

---

## 4. Verification Checklist

Before completing theme work:
- [ ] All SVG tags and CSS braces are balanced (no unclosed `<svg>`/`<g>` or `{`/`}`).
- [ ] Every `<use>` element uses `transform="translate(...) scale(...)"` instead of mixing `x`/`y` with `scale`.
- [ ] Existing non-Pop themes keep their own backgrounds/icons unaffected (`display: none` on `#popSceneBackdrop`, `.pop-container-top-rainbow`, and `.pop-form-ribbon`).
- [ ] Forms, inner banners, action cards, and text inside `.form-container` / `.bento-card` retain WCAG-readable contrast (`#0F172A` / `#1E1B4B` ink on `>= 94%` opaque white surfaces) and match the active Pop palette.
