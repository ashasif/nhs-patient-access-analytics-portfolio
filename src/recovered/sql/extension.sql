BEGIN;
CREATE SCHEMA p7_metrics;
CREATE TABLE p7_metrics.capacity_month (
 reporting_month date NOT NULL CHECK (extract(day from reporting_month)=1),
 department text NOT NULL CHECK (length(btrim(department))>0),
 available_slots integer NOT NULL CHECK (available_slots>=0),
 PRIMARY KEY(reporting_month,department)
);
CREATE TABLE p7_metrics.complaint_enrichment (
 complaint_id text PRIMARY KEY REFERENCES p7_extension_base.complaints(complaint_id),
 opened_date date NOT NULL,
 closed_date date CHECK (closed_date>=opened_date),
 category text NOT NULL CHECK (category IN ('Access and scheduling','Communication','Facilities','Other'))
);
\copy p7_metrics.capacity_month FROM '__CAPACITY_CSV__' WITH (FORMAT CSV, HEADER true, NULL '')
\copy p7_metrics.complaint_enrichment FROM '__COMPLAINT_CSV__' WITH (FORMAT CSV, HEADER true, NULL '')
CREATE VIEW p7_metrics.capacity_utilisation AS
WITH counts AS (SELECT reporting_month,department,count(*) FILTER(WHERE status IN ('Attended','DNA','Scheduled')) AS occupied_slots FROM p7_extension_base.appointments GROUP BY 1,2)
SELECT c.reporting_month,c.department,c.available_slots,coalesce(a.occupied_slots,0) AS occupied_slots,
 coalesce(a.occupied_slots,0)::numeric/nullif(c.available_slots,0) AS utilisation,
 coalesce(a.occupied_slots,0)>c.available_slots AS overbooked,
 c.available_slots>0 AS utilisation_defined
FROM p7_metrics.capacity_month c LEFT JOIN counts a USING(reporting_month,department);
CREATE VIEW p7_metrics.complaint_overdue AS
WITH detail AS (SELECT c.reporting_month,c.department,e.category,e.opened_date,e.closed_date,
 e.opened_date<=DATE '2027-01-01' AND (e.closed_date IS NULL OR e.closed_date>DATE '2027-01-01') AS is_open
 FROM p7_extension_base.complaints c JOIN p7_metrics.complaint_enrichment e USING(complaint_id))
SELECT reporting_month,department,category,count(*) AS complaints,count(*) FILTER(WHERE is_open) AS open_as_of,
 count(*) FILTER(WHERE is_open AND DATE '2027-01-01'-opened_date>20) AS overdue_as_of
FROM detail GROUP BY 1,2,3;
COMMIT;
