# Technical architecture and data contract

Three separate execution paths: (1) operational Excel/VBA and Power Query; (2) controlled PostgreSQL snapshot import with SQL reporting views; (3) Power BI import from versioned reporting CSVs. The SQLite companion is a separate validated batch demonstration. The components were qualified in isolation and selected integrations; full changed-data orchestration is not verified.

```mermaid
erDiagram
 DIM_MONTH ||--o{ CAPACITY : filters
 DIM_DEPARTMENT ||--o{ CAPACITY : filters
 DIM_MONTH ||--o{ COMPLAINT_CATEGORY : filters
 DIM_DEPARTMENT ||--o{ COMPLAINT_CATEGORY : filters
 DIM_MONTH ||--o{ FEEDBACK_RATING : filters
 DIM_DEPARTMENT ||--o{ FEEDBACK_RATING : filters
```

| Table | Grain | Key measures |
|---|---|---|
| p7_capacity | Month, fictional department | available_slots, occupied_slots, overbooked |
| p7_complaints | Month, department, fictional category | complaints, open_as_of, overdue_as_of |
| p7_feedback | Month, department, rating | responses |
| vw_appointment_kpi | Month, fictional department | appointments, attended, DNA, cancelled, scheduled, rates |
| vw_complaint_kpi | Month, fictional department | complaints, open/resolved, mean resolution days |
| vw_feedback_kpi | Month, fictional department | responses, mean rating, positive share |

Capacity utilisation = sum occupied / sum available; occupied means attended + DNA + scheduled, excluding cancelled. Zero denominator yields undefined utilisation. Overbooking is flagged per department-month. Complaint cutoff is simulated 2027-01-01; overdue means open at cutoff and older than 20 calendar days. Complaint dates and categories are deterministic fictional enrichment. Rating distribution is a count, not a population estimate. Do not average rates without their denominators. Public RTT and FFT sources have different grains and are not joined to fictional individual records.
