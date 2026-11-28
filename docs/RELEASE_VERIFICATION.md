# Release verification — synthetic portfolio

**Scope acceptance:** approved by the owner on 28 November 2026. Feature development is closed at the synthetic portfolio scope. Publication is a separate decision; this preparation record does not itself authorise a public release.

## Verified historical results

- Phase 7C clean extraction on the original laptop: 31/31 archive members, 6/6 CSV hashes, 10/10 batch tests, deterministic 47,000-event generation, byte-identical dashboard rebuild and six browser functional checks passed.
- Private Power BI: 98/98 DAX checks on A7; seven-page successor full refresh and filter interaction operator-attested, not independently rerun here.
- Phase 7D: 32-member archive SHA-256 `61630f86c0ca6ccf092809ffb8569c4efc38dedfe262a4089dbc51268201de8b`, verified on upload. Independent Linux Python execution confirmed the synthetic CSV hashes, batch tests and generator counts. HTML matched after normalising line endings.
- The final packaging correction preserves all six frozen CSVs, the data manifest and screenshot exactly; Git attributes prevent line-ending conversion of those frozen inputs. The HTML builder explicitly writes LF. No calculation or feature changes are made.

## Original specification and exclusions

Original dispositions: 7 passed in tested scope, 1 operator-attested, 8 partial, 11 open. The requirements register retains these dispositions and separately records the accepted scope decision. Deferred items include incremental warehouse ingestion, original VBA batch integration, full warehouse exceptions, live audit, full public-source coverage and approval, the manual workflow benchmark, the public PBIP and full screenshot collection. No productivity savings, production readiness, clinical deployment or full source-to-report replay are claimed.

## Governance

The owner confirmed code ownership or permission to license under MIT and approved a clean separate repository. The historical repository, private Power BI project, unapproved NHS extracts and Office binaries are excluded. The cropped fictional Power BI screenshot passed visible-content review. Preliminary screening does not certify absence of secrets, dependencies or copyright risks. See GOVERNANCE.md for licensing boundaries. The corrected archive hash and verification results are recorded in the separate release review report; explicit publication approval is required before creating or exposing a public repository.
