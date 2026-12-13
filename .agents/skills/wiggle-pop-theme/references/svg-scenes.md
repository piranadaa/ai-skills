# SVG Symbols & Scene Backdrops Reference

Embed these `<defs>` symbols once in your document body, then render `#popSceneBackdrop` (`z-index: -1; pointer-events: none;`) and toggle visibility with CSS on `body.theme-poprainbow`, `body.theme-stickeryellow`, `body.theme-poppink`, and `body.theme-cobaltsky`.

## 1. Shared SVG Symbol Library (`<defs>`)

```html
<svg width="0" height="0" style="position:absolute;overflow:hidden;" aria-hidden="true">
  <defs>
    <!-- Seamless Plump 6-Petal Daisy Silhouette -->
    <path id="wigglePetalShape" d="M 19.92 -11.5 C 51.16 -22.78, 51.16 22.78, 19.92 11.5 C 45.3 32.92, 5.85 55.69, 0 23 C -5.85 55.69, -45.3 32.92, -19.92 11.5 C -51.16 22.78, -51.16 -22.78, -19.92 -11.5 C -45.3 -32.92, -5.85 -55.69, 0 -23 C 5.85 -55.69, 45.3 -32.92, 19.92 -11.5 Z"/>

    <!-- Standard Smiley Daisy (Soft Shadow + Pure White Petals + #FFD200 Face) -->
    <g id="wiggleSmileyDaisy">
      <use href="#wigglePetalShape" transform="translate(2.5, 4)" fill="rgba(15, 23, 42, 0.14)"/>
      <use href="#wigglePetalShape" fill="#ffffff"/>
      <circle cx="0" cy="0" r="20.5" fill="#ffd200"/>
      <ellipse cx="-6" cy="-4.2" rx="2.6" ry="5.4" fill="#18181b"/>
      <ellipse cx="6" cy="-4.2" rx="2.6" ry="5.4" fill="#18181b"/>
      <path d="M-12.5 3.6 C-9.2 14.8, 9.2 14.8, 12.5 3.6" fill="none" stroke="#18181b" stroke-width="3.2" stroke-linecap="round"/>
    </g>

    <!-- Meadow Variant (Yellow Offset Drop Shadow on Green Grass) -->
    <g id="wiggleMeadowDaisy">
      <use href="#wigglePetalShape" transform="translate(3.2, 4.2)" fill="#fad201"/>
      <use href="#wigglePetalShape" fill="#ffffff"/>
      <circle cx="0" cy="0" r="20.5" fill="#ffd200"/>
      <ellipse cx="-6" cy="-4.2" rx="2.6" ry="5.4" fill="#18181b"/>
      <ellipse cx="6" cy="-4.2" rx="2.6" ry="5.4" fill="#18181b"/>
      <path d="M-12.5 3.6 C-9.2 14.8, 9.2 14.8, 12.5 3.6" fill="none" stroke="#18181b" stroke-width="3.2" stroke-linecap="round"/>
    </g>

    <!-- Mini Accent Daisy (No Face) -->
    <g id="wiggleMiniDaisy">
      <use href="#wigglePetalShape" transform="scale(0.62)" fill="#ffffff"/>
      <circle cx="0" cy="0" r="11" fill="#ffd200"/>
    </g>

    <!-- Smooth Concentric Heart Shape -->
    <path id="wiggleHeartShape" d="M 0 36 C -16 26 -42 8 -42 -14 C -42 -30 -27 -38 -15 -34 C -6 -31 -2 -23 0 -18 C 2 -23 6 -31 15 -34 C 27 -38 42 -30 42 -14 C 42 8 16 26 0 36 Z"/>

    <!-- Crisp 4-Point Sparkle -->
    <path id="wiggleSparkle" d="M0 -18 L4.4 -4.4 L18 0 L4.4 4.4 L0 18 L-4.4 4.4 L-18 0 L-4.4 -4.4 Z"/>
  </defs>
</svg>
```

---

## 2. Four Responsive Viewport Backdrop Scenes

Place inside `<div id="popSceneBackdrop" class="pop-scene-backdrop" aria-hidden="true">`:

```html
<!-- Scene 1: poprainbow (#0095E8 Sky + #65B32E Meadow Hill + 5-Band Rainbow + Meadow Daisies) -->
<svg class="pop-scene-svg pop-scene-poprainbow" viewBox="0 0 1440 900" preserveAspectRatio="xMidYMid slice">
  <rect width="1440" height="900" fill="#0095e8"/>
  <g transform="translate(720, 560)">
    <path d="M-410 0 A410 385 0 0 1 410 0" fill="none" stroke="#ec1c24" stroke-width="195"/>
    <path d="M-410 0 A410 385 0 0 1 410 0" fill="none" stroke="#f58220" stroke-width="155"/>
    <path d="M-410 0 A410 385 0 0 1 410 0" fill="none" stroke="#fad201" stroke-width="115"/>
    <path d="M-410 0 A410 385 0 0 1 410 0" fill="none" stroke="#009944" stroke-width="75"/>
    <path d="M-410 0 A410 385 0 0 1 410 0" fill="none" stroke="#004ea2" stroke-width="36"/>
  </g>
  <use href="#wiggleSparkle" fill="#fad201" transform="translate(135, 115) scale(1.1)"/>
  <use href="#wiggleSparkle" fill="#ec1c24" transform="translate(275, 225) scale(0.9)"/>
  <use href="#wiggleSparkle" fill="#004ea2" transform="translate(95, 345) scale(0.8)"/>
  <use href="#wiggleSparkle" fill="#fad201" transform="translate(1285, 125) scale(1.15)"/>
  <use href="#wiggleSparkle" fill="#ec1c24" transform="translate(1155, 235) scale(0.85)"/>
  <use href="#wiggleSparkle" fill="#f58220" transform="translate(1345, 360) scale(0.95)"/>
  <use href="#wiggleSparkle" fill="#009944" transform="translate(195, 440) scale(0.85)"/>
  <circle cx="220" cy="145" r="7.5" fill="#ffffff"/>
  <circle cx="1215" cy="145" r="7.5" fill="#ffffff"/>
  <circle cx="85" cy="245" r="7" fill="#ffffff"/>
  <circle cx="1365" cy="245" r="7" fill="#ffffff"/>
  <path d="M-20 535 Q360 465 720 535 T1460 515 L1460 920 L-20 920 Z" fill="#65b32e" stroke="#ffffff" stroke-width="7"/>
  <use href="#wiggleMeadowDaisy" transform="translate(175, 705) scale(1.85) rotate(-8)"/>
  <use href="#wiggleMeadowDaisy" transform="translate(1265, 700) scale(1.85) rotate(8)"/>
  <use href="#wiggleMiniDaisy" transform="translate(1210, 290) scale(1.05) rotate(12)"/>
  <use href="#wiggleSmileyDaisy" transform="translate(215, 285) scale(1.0) rotate(-10)"/>
  <use href="#wiggleSparkle" fill="#fad201" transform="translate(340, 625) scale(0.95)"/>
  <use href="#wiggleSparkle" fill="#ec1c24" transform="translate(1105, 620) scale(0.95)"/>
</svg>

<!-- Scene 2: stickeryellow (#F7BC00 Mustard + Rainbow Smiley Arch + Strawberry/Heart Stickers) -->
<svg class="pop-scene-svg pop-scene-stickeryellow" viewBox="0 0 1440 900" preserveAspectRatio="xMidYMid slice">
  <rect width="1440" height="900" fill="#f7bc00"/>
  <g transform="translate(205, 315) rotate(-6) scale(0.95)">
    <path d="M-190 0 A190 175 0 0 1 190 0" fill="none" stroke="#18181b" stroke-width="92" stroke-linecap="butt"/>
    <path d="M-190 0 A190 175 0 0 1 190 0" fill="none" stroke="#ec1c24" stroke-width="86" stroke-linecap="butt"/>
    <path d="M-190 0 A190 175 0 0 1 190 0" fill="none" stroke="#f58220" stroke-width="66" stroke-linecap="butt"/>
    <path d="M-190 0 A190 175 0 0 1 190 0" fill="none" stroke="#fad201" stroke-width="46" stroke-linecap="butt"/>
    <path d="M-190 0 A190 175 0 0 1 190 0" fill="none" stroke="#009944" stroke-width="28" stroke-linecap="butt"/>
    <path d="M-190 0 A190 175 0 0 1 190 0" fill="none" stroke="#004ea2" stroke-width="11" stroke-linecap="butt"/>
    <use href="#wiggleSmileyDaisy" transform="translate(-140, -18) scale(1.18)"/>
    <use href="#wiggleSmileyDaisy" transform="translate(140, -18) scale(1.18)"/>
    <use href="#wiggleMiniDaisy" transform="translate(0, -144) scale(0.92)"/>
  </g>
  <g transform="translate(1265, 175) rotate(8)">
    <circle cx="0" cy="0" r="82" fill="#ffe640" stroke="#18181b" stroke-width="3.5"/>
    <path d="M0 -38 C32 -38 44 -10 34 22 C26 46 10 54 0 54 C-10 54 -26 46 -34 22 C-44 -10 -32 -38 0 -38 Z" fill="#ec1c24" stroke="#18181b" stroke-width="3"/>
    <path d="M-22 -36 L-9 -22 L0 -42 L10 -22 L22 -36 L10 -50 L-10 -50 Z" fill="#009944" stroke="#18181b" stroke-width="2.5"/>
    <circle cx="-10" cy="-2" r="3.4" fill="#18181b"/><circle cx="10" cy="-2" r="3.4" fill="#18181b"/>
    <path d="M-8 10 Q0 18 8 10" fill="none" stroke="#18181b" stroke-width="2.8" stroke-linecap="round"/>
  </g>
  <use href="#wiggleHeartShape" transform="translate(175, 675) rotate(-10) scale(1.55)" fill="#ec1c24"/>
  <use href="#wiggleHeartShape" transform="translate(175, 675) rotate(-10) scale(1.2)" fill="#fad201"/>
  <use href="#wiggleHeartShape" transform="translate(175, 675) rotate(-10) scale(0.85)" fill="#009944"/>
  <use href="#wiggleHeartShape" transform="translate(175, 675) rotate(-10) scale(0.5)" fill="#004ea2"/>
  <use href="#wiggleSmileyDaisy" transform="translate(1240, 710) scale(1.9) rotate(-8)"/>
  <g transform="translate(1335, 515) rotate(-16)">
    <use href="#wiggleHeartShape" transform="scale(0.95)" fill="#ff5ca8"/>
    <ellipse cx="0" cy="4" rx="54" ry="12" fill="none" stroke="#ffe640" stroke-width="7"/>
  </g>
</svg>

<!-- Scene 3: poppink (#FF3B6B Hot Coral Pink + Concentric Rainbow Hearts + Smiley Daisies) -->
<svg class="pop-scene-svg pop-scene-poppink" viewBox="0 0 1440 900" preserveAspectRatio="xMidYMid slice">
  <rect width="1440" height="900" fill="#ff3b6b"/>
  <g transform="translate(175, 455) rotate(-10) scale(3.5)">
    <use href="#wiggleHeartShape" fill="#0072bc"/>
    <use href="#wiggleHeartShape" transform="scale(0.82)" fill="#009a49"/>
    <use href="#wiggleHeartShape" transform="scale(0.64)" fill="#ffcc00"/>
    <use href="#wiggleHeartShape" transform="scale(0.46)" fill="#f36f21"/>
    <use href="#wiggleHeartShape" transform="scale(0.28)" fill="#e61e2a"/>
  </g>
  <g transform="translate(1275, 455) rotate(10) scale(3.5)">
    <use href="#wiggleHeartShape" fill="#0072bc"/>
    <use href="#wiggleHeartShape" transform="scale(0.82)" fill="#009a49"/>
    <use href="#wiggleHeartShape" transform="scale(0.64)" fill="#ffcc00"/>
    <use href="#wiggleHeartShape" transform="scale(0.46)" fill="#f36f21"/>
    <use href="#wiggleHeartShape" transform="scale(0.28)" fill="#e61e2a"/>
  </g>
  <use href="#wiggleSmileyDaisy" transform="translate(215, 200) scale(1.75) rotate(-8)"/>
  <use href="#wiggleSmileyDaisy" transform="translate(1235, 205) scale(1.7) rotate(10)"/>
  <use href="#wiggleSmileyDaisy" transform="translate(195, 735) scale(1.85) rotate(8)"/>
  <use href="#wiggleSmileyDaisy" transform="translate(1245, 735) scale(1.8) rotate(-10)"/>
  <use href="#wiggleSparkle" fill="#ffcc00" transform="translate(365, 125) scale(0.95)"/>
  <use href="#wiggleSparkle" fill="#ffffff" transform="translate(1095, 130) scale(0.9)"/>
</svg>

<!-- Scene 4: cobaltsky (#0E4BA5 Deep Cobalt + Corner Rainbow Arcs + Daisies & Stars) -->
<svg class="pop-scene-svg pop-scene-cobaltsky" viewBox="0 0 1440 900" preserveAspectRatio="xMidYMid slice">
  <rect width="1440" height="900" fill="#0e4ba5"/>
  <g transform="translate(1440, 900)">
    <circle cx="0" cy="0" r="650" fill="none" stroke="#ec1c24" stroke-width="58"/>
    <circle cx="0" cy="0" r="594" fill="none" stroke="#f58220" stroke-width="58"/>
    <circle cx="0" cy="0" r="538" fill="none" stroke="#fad201" stroke-width="58"/>
    <circle cx="0" cy="0" r="482" fill="none" stroke="#009944" stroke-width="58"/>
    <circle cx="0" cy="0" r="426" fill="none" stroke="#1d4ed8" stroke-width="58"/>
  </g>
  <use href="#wiggleSmileyDaisy" transform="translate(195, 225) scale(1.6) rotate(-8)"/>
  <use href="#wiggleSmileyDaisy" transform="translate(1245, 365) scale(1.85) rotate(8)"/>
  <use href="#wiggleSmileyDaisy" transform="translate(190, 685) scale(1.5) rotate(12)"/>
  <use href="#wiggleMiniDaisy" transform="translate(1035, 745) scale(1.45) rotate(-6)"/>
  <use href="#wiggleSparkle" fill="#fad201" transform="translate(340, 135) scale(1.05)"/>
  <use href="#wiggleSparkle" fill="#ffffff" transform="translate(1305, 165) scale(1.1)"/>
</svg>
```

---

## 3. Hero Mascot Badge & Clock Mini Icon

```html
<!-- Inside .hero-mascot-badge -->
<svg class="hero-mascot-pop" width="44" height="44" viewBox="0 0 56 56" fill="none">
  <rect x="2" y="2" width="52" height="52" rx="16" fill="#0095e8"/>
  <path d="M2 35 Q16 28 28 35 T54 34 L54 54 L2 54 Z" fill="#65b32e"/>
  <use href="#wiggleSmileyDaisy" transform="translate(28, 28) scale(0.43)"/>
  <use href="#wiggleSparkle" fill="#fad201" transform="translate(10, 11) scale(0.28)"/>
  <use href="#wiggleSparkle" fill="#ffffff" transform="translate(46, 12) scale(0.26)"/>
</svg>
```

```javascript
// Clock capsule icon swap in JS when active theme is one of the 4 Wiggle Pop keys
iconEl.innerHTML = '<svg width="24" height="24" viewBox="-56 -56 112 112" style="display:block;"><use href="#wiggleSmileyDaisy"/></svg>';
```

---

## 4. Inner View Top Rainbow Bar & Smiley Daisy Header Ribbon

Place inside `.form-container` / sub-page views (hidden by CSS unless one of the 4 Pop themes is active):

```html
<div class="pop-container-top-rainbow" aria-hidden="true"></div>

<div class="pop-form-ribbon" aria-hidden="true">
  <svg viewBox="0 0 900 48" preserveAspectRatio="xMidYMid slice" class="pop-form-ribbon-svg">
    <path class="pop-ribbon-wave" d="M-10 34 Q220 12 450 30 T910 24 L910 56 L-10 56 Z"/>
    <g transform="translate(54, 46)">
      <path d="M-76 0 A76 62 0 0 1 76 0" fill="none" stroke="#ec1c24" stroke-width="26"/>
      <path d="M-76 0 A76 62 0 0 1 76 0" fill="none" stroke="#f58220" stroke-width="21"/>
      <path d="M-76 0 A76 62 0 0 1 76 0" fill="none" stroke="#fad201" stroke-width="16"/>
      <path d="M-76 0 A76 62 0 0 1 76 0" fill="none" stroke="#009944" stroke-width="11"/>
      <path d="M-76 0 A76 62 0 0 1 76 0" fill="none" stroke="#004ea2" stroke-width="6"/>
    </g>
    <use href="#wiggleSmileyDaisy" transform="translate(106, 25) scale(0.36) rotate(-10)"/>
    <use href="#wiggleMiniDaisy" transform="translate(160, 14) scale(0.42) rotate(12)"/>
    <use href="#wiggleSparkle" fill="#fad201" transform="translate(215, 24) scale(0.55)"/>
    <use href="#wiggleSparkle" fill="#ffffff" transform="translate(335, 13) scale(0.35)"/>
    <circle cx="465" cy="14" r="3" fill="#ffffff"/>
    <use href="#wiggleSparkle" fill="#fad201" transform="translate(620, 15) scale(0.45)"/>
    <use href="#wiggleMiniDaisy" transform="translate(748, 30) scale(0.46) rotate(-14)"/>
    <use href="#wiggleSmileyDaisy" transform="translate(822, 24) scale(0.38) rotate(10)"/>
    <use href="#wiggleSparkle" fill="#ec1c24" transform="translate(866, 14) scale(0.45)"/>
  </svg>
</div>
```
