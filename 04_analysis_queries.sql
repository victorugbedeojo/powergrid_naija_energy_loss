-- PowerGrid Naija: analysis queries (all read from the views in 03_views.sql)
USE powergrid_naija;

-- Q1: ATC&C loss by month
SELECT month_start, billing_eff_pct, collection_eff_pct, atcc_loss_pct
FROM vw_monthly_atcc_loss ORDER BY month_start;

-- Q2: Worst 10 feeders by ATC&C loss
SELECT feeder_name, business_unit_name, feeder_type,
       billing_eff_pct, collection_eff_pct, atcc_loss_pct
FROM vw_feeder_scorecard ORDER BY atcc_loss_pct DESC LIMIT 10;

-- Q3: Collection by tariff band
SELECT tariff_band, COUNT(*) AS customers,
       ROUND(SUM(billed_ngn) / 1000000, 1) AS billed_m_ngn,
       ROUND(SUM(paid_ngn) / 1000000, 1)   AS paid_m_ngn,
       ROUND(SUM(paid_ngn) / SUM(billed_ngn) * 100, 1) AS collection_eff_pct
FROM vw_customer_summary GROUP BY tariff_band ORDER BY tariff_band;

-- Q4: Collection by meter type
SELECT meter_type, COUNT(*) AS customers,
       ROUND(SUM(billed_ngn) / 1000000, 1) AS billed_m_ngn,
       ROUND(SUM(paid_ngn) / 1000000, 1)   AS paid_m_ngn,
       ROUND(SUM(paid_ngn) / SUM(billed_ngn) * 100, 1) AS collection_eff_pct
FROM vw_customer_summary GROUP BY meter_type ORDER BY collection_eff_pct;

-- Q5: Top 10 customers by unpaid amount
SELECT customer_id, customer_type, meter_type, tariff_band, feeder_name,
       ROUND(billed_ngn / 1000000, 2) AS billed_m_ngn,
       ROUND(paid_ngn / 1000000, 2)   AS paid_m_ngn,
       ROUND((billed_ngn - paid_ngn) / 1000000, 2) AS unpaid_m_ngn
FROM vw_customer_summary ORDER BY (billed_ngn - paid_ngn) DESC LIMIT 10;

-- Q6: Outages by cause
SELECT cause, COUNT(*) AS outages, ROUND(SUM(duration_hours)) AS total_hours,
       ROUND(AVG(duration_hours), 1) AS avg_hours,
       ROUND(SUM(customer_hours_lost)) AS customer_hours_lost,
       ROUND(SUM(duration_hours) / (SELECT SUM(duration_hours) FROM vw_outage_detail) * 100, 1) AS pct_of_total_hours
FROM vw_outage_detail GROUP BY cause ORDER BY total_hours DESC;

-- Q7: Feeders with the most outage hours
SELECT feeder_name, feeder_type, outages, ROUND(outage_hours) AS total_hours,
       ROUND(customer_hours_lost) AS customer_hours_lost
FROM vw_feeder_scorecard ORDER BY outage_hours DESC LIMIT 10;

-- Q8: Loss and outages by feeder type
SELECT feeder_type, COUNT(*) AS feeders,
       ROUND(AVG(atcc_loss_pct), 1) AS avg_feeder_loss_pct,
       ROUND(AVG(outage_hours)) AS avg_outage_hours_per_feeder
FROM vw_feeder_scorecard GROUP BY feeder_type ORDER BY avg_feeder_loss_pct DESC;

-- Q9: Complaints by type
SELECT complaint_type, COUNT(*) AS complaints,
       ROUND(AVG(resolution_days), 1) AS avg_days_to_resolve,
       SUM(status = 'Escalated') AS escalated,
       SUM(status = 'Open')      AS still_open
FROM vw_complaint_detail GROUP BY complaint_type ORDER BY complaints DESC;

-- Q10: Complaints per 100 customers, by meter type
SELECT meter_type, COUNT(*) AS customers, SUM(complaints) AS complaints,
       ROUND(SUM(complaints) / COUNT(*) * 100, 1) AS complaints_per_100_customers
FROM vw_customer_summary GROUP BY meter_type ORDER BY complaints_per_100_customers DESC;

-- Q11: Do feeders with more complaints collect less? (window function: NTILE)
WITH ranked AS (
  SELECT feeder_name, complaints_per_100, collection_eff_pct, atcc_loss_pct,
         NTILE(4) OVER (ORDER BY complaints_per_100) AS quartile
  FROM vw_feeder_scorecard
)
SELECT quartile,
       COUNT(*) AS feeders,
       ROUND(AVG(complaints_per_100), 1) AS avg_complaints_per_100,
       ROUND(AVG(collection_eff_pct), 1) AS avg_collection_pct,
       ROUND(AVG(atcc_loss_pct), 1)      AS avg_loss_pct
FROM ranked
GROUP BY quartile
ORDER BY quartile;
