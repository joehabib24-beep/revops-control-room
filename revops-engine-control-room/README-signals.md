# Signals from CSV → `signals.json`

The control room (`index.html`) will automatically load `signals.json` (if present) to drive:

- tool status (`nominal|watch|critical`)
- “why” text
- severity (0–100)
- delta (optional)
- Insights Inbox change detection

## Quick start

- **Option A (copy sample):**
  - Copy `signals.sample.json` to `signals.json`

- **Option B (generate from CSV):**
  - Export a report to CSV (or create one in Sheets)
  - Use the template headers from `signals.template.csv`
  - Run:

```bash
cd "/Users/joe/Documents/Claude/Artifacts/revops-engine-control-room"
ruby generate_signals_from_csv.rb signals.csv signals.json
```

Then refresh the control room page (served via a local HTTP server).

## CSV format

Header row is required:

- `slug` (required): must match the artifact folder slug (e.g. `forecast-commit-tracker`)
- `status` (optional): `nominal`, `watch`, or `critical`
- `severity` (optional): number \(0–100\)
- `delta` (optional): number (positive = worse / rising risk; negative = easing)
- `why` (optional): short explanation shown in UI

## Notes

- Any slug not present in the CSV keeps its existing (demo) status in the dashboard.
- If you want “full coverage”, include one row per tool slug.

