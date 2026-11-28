# NHS Patient Access & Experience Intelligence

An independent healthcare analytics portfolio project demonstrating operational data validation, reproducible reporting and business intelligence using fictional outpatient service records and separately governed NHS England aggregate candidates. Not affiliated with or endorsed by the NHS; not a clinical or production system.

**Scope:** Owner-approved synthetic portfolio demonstration (28 November 2026). Feature development is closed at this scope; the original specification is not fully implemented. This package contains synthetic reporting extracts only. The full seven-page Power BI project and historical public-source candidate data are deliberately excluded.

## Project at a glance

| Component | Implementation / verified scope |
|---|---|
| Operational front end | Excel VBA forms for appointments, complaints and feedback; audit events |
| Ingestion | Power Query transformations; isolated Excel negative-case fixtures |
| Batch processing | Separate Python/SQLite companion with validation, replay protection, exceptions and backup |
| Warehouse | PostgreSQL original snapshot loader and guarded snapshot successor |
| BI | Private Power BI report: 7 pages, 15 model tables, 29 measures, 25 relationships |
| Testing | Original six-table loader reconciled 87,535 records; extended DAX suite 98/98 on A7 |

The private demonstration covers 40,000 appointments, 2,000 complaints and 5,000 feedback submissions across 24 simulated months. The BI layer reads exported CSVs, not a live PostgreSQL connection. The December 2026 period and 1 January 2027 evaluation date are simulation assumptions.

## Example findings (fictional only)

- Booking-based utilisation: 36,019 occupied / 40,249 available slots (89.49%, rounded).
- Open complaints at simulated cutoff: 747; overdue: 678 using a fictional 20-calendar-day target.
- Feedback responses: 5,000; five rating bands.

## Architecture

```mermaid
flowchart LR
  A[Independent synthetic generator] --> B[Excel VBA operational interface]
  A --> C[Power Query / controlled extracts]
  B --> C
  D[Public NHS aggregate candidates] --> E[Source-specific validation]
  E --> F[PostgreSQL snapshot warehouse]
  C --> F
  G[Python SQLite batch companion] -. separate validated workflow .-> C
  F --> H[Reporting CSV snapshots]
  H --> I[Power BI import model]
  I --> J[Seven-page private dashboard]
  H --> K[Synthetic-only portfolio extracts]
```

Conceptual architecture: the companion is not integrated with the VBA UI; there is no verified automated Excel-to-PostgreSQL-to-Power BI orchestration. Public and fictional grains remain separate.

## Explore the portfolio

- [Setup](docs/SETUP.md) and [demonstration](docs/DEMO.md)
- [Architecture and data contract](docs/ARCHITECTURE.md)
- [Evaluation and limitations](docs/EVALUATION.md)
- [Governance](docs/GOVERNANCE.md) and [requirements register](docs/REQUIREMENTS.csv)
- `data/synthetic/`: selected frozen reporting extracts (not patient-level data)
- `src/`: qualified independent batch companion; `tests/` contains its original tests

No real patient records are used. Do not infer real patient outcomes from fictional KPIs. Public-source candidate results are withheld until source identity, reconciliation and reuse approval are resolved. Original source code is licensed under MIT; see [LICENSE](LICENSE) and [licensing scope](docs/GOVERNANCE.md).

## Dashboard demonstration

Open [`dashboard/index.html`](dashboard/index.html) locally in a browser. This offline synthetic-only dashboard uses verified reporting aggregates and supports department and reporting month filters. It is a new browser companion, **not** a Power BI report or a replacement for the private seven-page PBIP. No remote services or libraries are required. All six browser functional checks passed in Phase 7C on a clean extraction on the original laptop.

![Private Power BI demonstration — fictional Orthopaedics cohort](docs/images/powerbi_orthopaedics.png)

Actual Power BI screenshot, cropped to the report canvas: Orthopaedics, all 24 simulated months. It is not an unfiltered screenshot or a screenshot of the new browser dashboard.

The recovered fixed-seed generator is in `scripts/generate_synthetic.py`; see [generator comparison](docs/GENERATOR_REPRODUCTION.json) for the projection-level reconciliation against historical inputs. Historical VBA, M and PostgreSQL extension SQL examples are under `src/recovered/`.

See [release verification and remaining gates](docs/RELEASE_VERIFICATION.md). The release preparation record identifies the verification and publication gates; public availability is a separate owner decision.
