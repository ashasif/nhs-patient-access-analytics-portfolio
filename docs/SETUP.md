# Setup — synthetic reporting portfolio

Requirements: Python 3.12 or compatible, standard library; no external packages. From the portfolio root on Windows:

```powershell
python scripts/verify_synthetic.py
$env:PYTHONPATH = (Resolve-Path src).Path
python -m unittest discover -s tests -v
```

The first command verifies the six selected aggregate files against their SHA-256 manifest and reconciles the three extension tables. The second command runs the standalone batch companion fixtures in temporary directories; these are not a requalification of the warehouse or Power BI report. No database server or Office is required. These commands passed during Phase 7C in a clean extraction on the original laptop. They do not regenerate the original 47,000 operational events.

The full report is private. Its template has 23 dataset bindings, including public candidate data. Do not delete the public files and expect the existing model to work. A separate synthetic-only report must be built and qualified before publishing a Power BI project.

## Offline dashboard and generator

Open `dashboard/index.html` with a browser. Select Cardiology and 2025-01; the feedback card should read 61. Clear both filters to restore the full totals. Rebuild the HTML from the six extracts with `python scripts/build_dashboard.py` (writes `dashboard/index.html`). No external dependencies.

Generate the original fictional event projection into a new folder with `python scripts/generate_synthetic.py generated_events`. This uses the recovered Phase 3 RC fixed-seed function; no patient-ID assignment, SQL or Excel integration is implied. Compare `docs/GENERATOR_REPRODUCTION.json` for the qualification outcome. Do not overwrite frozen inputs.

On Linux/macOS, from the root:

```sh
python3 scripts/verify_synthetic.py
PYTHONPATH=src python3 -m unittest discover -s tests -v
python3 scripts/build_dashboard.py
```

The Git attributes preserve exact bytes of all frozen synthetic data files and use LF for other text. The dashboard builder explicitly writes LF on all platforms. Do not re-save the pinned CSVs in spreadsheet software.
