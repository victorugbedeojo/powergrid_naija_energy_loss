-- PowerGrid Naija: analysis views (these are the tables Power BI connects to)
USE powergrid_naija;

-- View 1: monthly ATC&C loss
CREATE OR REPLACE VIEW vw_monthly_atcc_loss AS
WITH rec AS (
  SELECT received_month AS month_start, SUM(energy_received_kwh) AS received_kwh
  FROM energy_received GROUP BY received_month
),
bill AS (
  SELECT billing_month AS month_start,
         SUM(energy_billed_kwh) AS billed_kwh, SUM(amount_billed_ngn) AS billed_ngn
  FROM billing GROUP BY billing_month
),
pay AS (
  SELECT billing_month AS month_start, SUM(amount_paid_ngn) AS paid_ngn
  FROM payments GROUP BY billing_month
)
SELECT r.month_start, r.received_kwh, b.billed_kwh, b.billed_ngn, p.paid_ngn,
       ROUND(b.billed_kwh / r.received_kwh * 100, 1) AS billing_eff_pct,
       ROUND(p.paid_ngn / b.billed_ngn * 100, 1)     AS collection_eff_pct,
       ROUND((1 - (b.billed_kwh / r.received_kwh)
                * (p.paid_ngn / b.billed_ngn)) * 100, 1) AS atcc_loss_pct
FROM rec r
JOIN bill b ON b.month_start = r.month_start
JOIN pay  p ON p.month_start = r.month_start;

-- View 2: feeder by month (base view for feeder analysis)
CREATE OR REPLACE VIEW vw_feeder_monthly AS
WITH rec AS (
  SELECT feeder_id, received_month AS month_start,
         SUM(energy_received_kwh) AS received_kwh
  FROM energy_received GROUP BY feeder_id, received_month
),
bill AS (
  SELECT c.feeder_id, b.billing_month AS month_start,
         SUM(b.energy_billed_kwh) AS billed_kwh,
         SUM(b.amount_billed_ngn) AS billed_ngn
  FROM billing b JOIN customers c ON c.customer_id = b.customer_id
  GROUP BY c.feeder_id, b.billing_month
),
pay AS (
  SELECT c.feeder_id, p.billing_month AS month_start,
         SUM(p.amount_paid_ngn) AS paid_ngn
  FROM payments p JOIN customers c ON c.customer_id = p.customer_id
  GROUP BY c.feeder_id, p.billing_month
)
SELECT r.feeder_id, f.feeder_name, f.feeder_type, f.voltage_kv,
       bu.business_unit_name, bu.zone, r.month_start,
       r.received_kwh,
       COALESCE(b.billed_kwh, 0) AS billed_kwh,
       COALESCE(b.billed_ngn, 0) AS billed_ngn,
       COALESCE(p.paid_ngn, 0)   AS paid_ngn
FROM rec r
JOIN feeders f ON f.feeder_id = r.feeder_id
JOIN business_units bu ON bu.business_unit_id = f.business_unit_id
LEFT JOIN bill b ON b.feeder_id = r.feeder_id AND b.month_start = r.month_start
LEFT JOIN pay  p ON p.feeder_id = r.feeder_id AND p.month_start = r.month_start;

-- View 3: outage detail
CREATE OR REPLACE VIEW vw_outage_detail AS
SELECT o.outage_id, o.feeder_id, f.feeder_name, f.feeder_type, f.voltage_kv,
       bu.business_unit_name, bu.zone,
       o.outage_start, o.outage_end, DATE(o.outage_start) AS outage_date,
       o.duration_hours, o.cause, o.outage_type, o.customers_affected,
       ROUND(o.duration_hours * o.customers_affected, 1) AS customer_hours_lost
FROM outages o
JOIN feeders f ON f.feeder_id = o.feeder_id
JOIN business_units bu ON bu.business_unit_id = f.business_unit_id;

-- View 4: complaint detail
CREATE OR REPLACE VIEW vw_complaint_detail AS
SELECT cp.complaint_id, cp.customer_id, c.customer_type, c.meter_type, c.tariff_band,
       c.feeder_id, f.feeder_name, bu.zone,
       cp.complaint_type, cp.channel, cp.date_logged, cp.date_resolved,
       cp.resolution_days, cp.status
FROM complaints cp
JOIN customers c ON c.customer_id = cp.customer_id
JOIN feeders f ON f.feeder_id = c.feeder_id
JOIN business_units bu ON bu.business_unit_id = f.business_unit_id;

-- View 5: customer summary (billed, paid and complaints per customer)
CREATE OR REPLACE VIEW vw_customer_summary AS
WITH bill AS (
  SELECT customer_id, SUM(energy_billed_kwh) AS billed_kwh,
         SUM(amount_billed_ngn) AS billed_ngn
  FROM billing GROUP BY customer_id
),
pay AS (
  SELECT customer_id, SUM(amount_paid_ngn) AS paid_ngn
  FROM payments GROUP BY customer_id
),
cmp AS (
  SELECT customer_id, COUNT(*) AS complaints
  FROM complaints GROUP BY customer_id
)
SELECT c.customer_id, c.customer_type, c.meter_type, c.tariff_band,
       c.feeder_id, f.feeder_name, c.status,
       COALESCE(b.billed_kwh, 0) AS billed_kwh,
       COALESCE(b.billed_ngn, 0) AS billed_ngn,
       COALESCE(p.paid_ngn, 0)   AS paid_ngn,
       COALESCE(m.complaints, 0) AS complaints
FROM customers c
JOIN feeders f ON f.feeder_id = c.feeder_id
LEFT JOIN bill b ON b.customer_id = c.customer_id
LEFT JOIN pay  p ON p.customer_id = c.customer_id
LEFT JOIN cmp  m ON m.customer_id = c.customer_id;

-- View 6: feeder scorecard (loss + outages + complaints, one row per feeder)
CREATE OR REPLACE VIEW vw_feeder_scorecard AS
WITH loss AS (
  SELECT feeder_id, feeder_name, feeder_type, voltage_kv, business_unit_name, zone,
         SUM(received_kwh) AS received_kwh, SUM(billed_kwh) AS billed_kwh,
         SUM(billed_ngn) AS billed_ngn, SUM(paid_ngn) AS paid_ngn
  FROM vw_feeder_monthly
  GROUP BY feeder_id, feeder_name, feeder_type, voltage_kv, business_unit_name, zone
),
out_f AS (
  SELECT feeder_id, COUNT(*) AS outages, SUM(duration_hours) AS outage_hours,
         SUM(customer_hours_lost) AS customer_hours_lost
  FROM vw_outage_detail GROUP BY feeder_id
),
cust AS (
  SELECT feeder_id, COUNT(*) AS customers, SUM(complaints) AS complaints
  FROM vw_customer_summary GROUP BY feeder_id
)
SELECT l.feeder_id, l.feeder_name, l.feeder_type, l.voltage_kv,
       l.business_unit_name, l.zone,
       l.received_kwh, l.billed_kwh, l.billed_ngn, l.paid_ngn,
       ROUND(l.billed_kwh / l.received_kwh * 100, 1) AS billing_eff_pct,
       ROUND(l.paid_ngn / l.billed_ngn * 100, 1)     AS collection_eff_pct,
       ROUND((1 - l.billed_kwh / l.received_kwh * l.paid_ngn / l.billed_ngn) * 100, 1) AS atcc_loss_pct,
       COALESCE(o.outages, 0)             AS outages,
       COALESCE(o.outage_hours, 0)        AS outage_hours,
       COALESCE(o.customer_hours_lost, 0) AS customer_hours_lost,
       c.customers,
       COALESCE(c.complaints, 0)          AS complaints,
       ROUND(COALESCE(c.complaints, 0) / c.customers * 100, 1) AS complaints_per_100
FROM loss l
LEFT JOIN out_f o ON o.feeder_id = l.feeder_id
LEFT JOIN cust  c ON c.feeder_id = l.feeder_id;
