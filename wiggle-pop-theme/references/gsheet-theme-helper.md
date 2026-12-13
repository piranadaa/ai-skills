# Google Sheets Theme Integration Helper (Apps Script)

Use this palette map and styling helper when an Apps Script project creates new Google Sheets tabs and should match the active Wiggle Pop web theme.

## 1. Sheet Theme Palette Map

```javascript
var SHEET_UI_THEMES = {
  poprainbow: {
    tabColor: '#0EA5E9',
    headerCols: ['#EF4444', '#F97316', '#EAB308', '#16A34A', '#06B6D4', '#2563EB', '#8B5CF6', '#EC4899'],
    headerTexts: ['#FFFFFF', '#FFFFFF', '#0F172A', '#FFFFFF', '#0F172A', '#FFFFFF', '#FFFFFF', '#FFFFFF'],
    bandBg: '#EFF6FF',
    altBg: '#FFFFFF',
    totalBg: '#FEF08A',
    totalText: '#0F172A',
    borderColor: '#0F172A',
    fontFamily: 'Prompt'
  },
  stickeryellow: {
    tabColor: '#FFD600',
    headerBg: '#FFD600',
    headerText: '#0F172A',
    bandBg: '#FEF9C3',
    altBg: '#FFFFFF',
    totalBg: '#0F172A',
    totalText: '#FFD600',
    borderColor: '#0F172A',
    fontFamily: 'Prompt'
  },
  poppink: {
    tabColor: '#FF2E7E',
    headerBg: '#FF2E7E',
    headerText: '#FFFFFF',
    bandBg: '#FCE7F3',
    altBg: '#FFFFFF',
    totalBg: '#9D174D',
    totalText: '#FFFFFF',
    borderColor: '#0F172A',
    fontFamily: 'Prompt'
  },
  cobaltsky: {
    tabColor: '#0E4FC4',
    headerBg: '#0E4FC4',
    headerText: '#FFFFFF',
    bandBg: '#DBEAFE',
    altBg: '#FFFFFF',
    totalBg: '#1E3A8A',
    totalText: '#FEF08A',
    borderColor: '#0F172A',
    fontFamily: 'Prompt'
  }
};
```

## 2. Apps Script Helper Rules

- Only apply styling when creating a **brand-new tab** (do not restyle user-edited tabs on every write).
- Read formulas (`getFormulas()`) and values (`getDisplayValues()`) before coloring rows so `TOTAL` / `=SUM(...)` summary rows get highlighted with `pal.totalBg` + bold text instead of being cleared or treated as data rows.
- Freeze Row 1 (`sheet.setFrozenRows(1)`), set header height (`sheet.setRowHeight(1, 30)`), and apply `fontFamily` (`Prompt`) for crisp Thai + Latin rendering in Google Sheets.
