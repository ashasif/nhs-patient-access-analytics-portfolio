# Demonstration guide

## Synthetic portfolio (3–5 minutes)

1. Explain the problem: monitoring fictional appointment bookings, complaints and experience while separating published aggregate pathways from fictional patients.
2. Show the architecture and the reporting-grain contract.
3. Run `python scripts/verify_synthetic.py` to reproduce aggregate totals and file integrity.
4. Explain the independent SQLite batch companion; run its unit tests using the setup guide.
5. Discuss what was tested, what is not production-ready and why historical public source extracts are withheld.

## Private full report (5–8 minutes)

Use a locally materialised copy of the seven-page template, not the original evidence. Refresh and inspect the seven pages. On the fictional capacity and experience page clear filters, compare 89.49%, 747, 678 and 5,000; select Cardiology and January 2025 and inspect the 61 feedback responses. Restore filters. Label public candidate views clearly and do not distribute them. Capture screenshots only after checking data, user details and visible paths. No new run is asserted by this guide.

## Offline browser demo

Open the synthetic dashboard; verify the four full-cohort cards, filter Cardiology and January 2025 (61 responses), and explain the fictional cutoff and capacity policy. Review the actual private Power BI screenshot separately. No published NHS data appears in the browser dashboard.
