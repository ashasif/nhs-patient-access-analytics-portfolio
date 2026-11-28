# Evaluation and limitations

Recorded local qualification (27–28 November 2026):

- Phase 7A.4: original PostgreSQL loader reconciled six source tables and 87,535 rows (including fictional patient identifiers). Negative tests and rollback passed. Original replay rejected unchanged; successor identical replay skipped. No incremental merge verified.
- Phase 7A.5: capacity and complaint SQL extension, zero-capacity handling and isolated reporting-role restrictions passed. Five SQL query timings: median 74.744 ms including psql overhead.
- Phase 7A.6: ten batch companion tests and targeted Excel Power Query fixtures passed on Windows; original VBA integration remains open.
- Phase 7A.7: 85 baseline plus 13 extension checks passed in Power BI. Phase 7A.8 clean rebuild compared with original A7 definitions after path substitution. Phase 7A.9 operator attested successful full refresh, unfiltered KPI totals and combined month/department filter. No independent new 98-check run on the seven-page report is claimed.
- Phase 7A.9: both historical evidence archives and ten reporting dataset hashes verified. Template screen: 115 files, zero flags, two skipped; not a security audit.

Observed load durations: original 1.045116 s, successor 0.911848 s, identical replay 0.066849 s. Single executions, not a comparative speed study. Manual benchmark produced no valid paired trials; retry skipped. No manual savings claimed. Full workflow benchmark remains open.

Historical NHS source identity/reconciliation, public release approval, incremental warehouse loading, VBA batch integration, full exception routing, live audit, complete independent source-to-report reproduction and comprehensive security review remain open. The owner accepted the narrower synthetic demonstration scope on 28 November 2026; open original requirements are deferred, not passed. See requirements register for scope. This project is an independent demonstration, not an NHS clinical product.

## Phase 7C verification

Clean extraction on the original laptop: 31/31 archive members, six synthetic CSV hashes, 10/10 batch tests, deterministic generation of 47,000 events, byte-identical dashboard reconstruction and six browser functional checks passed. This was not a fresh-machine or Git-clone reproduction, a visual accessibility audit, or a source-to-report replay.

## Final archive review

The uploaded 32-member Phase 7D archive matched its recorded SHA-256. In a separate Linux environment, the six pinned CSVs, ten batch tests and 47,000-event generator were verified; the dashboard rebuild matched after line-ending normalisation. This does not establish full pipeline reproduction. The corrected release uses explicit LF for the HTML build and preserves the frozen CSV bytes across Git checkouts.
