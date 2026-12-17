-- PowerGrid Naija: data validation after import
USE powergrid_naija;

-- 1. Row counts (expected values in the comments)
SELECT 'business_units' AS tbl, COUNT(*) AS rows_found FROM business_units   -- 6
UNION ALL SELECT 'feeders',         COUNT(*) FROM feeders          -- 36
UNION ALL SELECT 'customers',       COUNT(*) FROM customers        -- 2000
UNION ALL SELECT 'energy_received', COUNT(*) FROM energy_received  -- 432
UNION ALL SELECT 'billing',         COUNT(*) FROM billing          -- 22634
UNION ALL SELECT 'payments',        COUNT(*) FROM payments         -- 28814
UNION ALL SELECT 'outages',         COUNT(*) FROM outages          -- 600
UNION ALL SELECT 'complaints',      COUNT(*) FROM complaints;      -- 800

-- 2. Open complaints must be stored as NULL (expected: 16).
-- Note: some import tools skip rows with blank date cells. If complaints shows 784 rows,
-- the 16 open complaints were skipped and must be inserted with NULL for date_resolved
-- and resolution_days.
SELECT COUNT(*) AS open_complaints FROM complaints WHERE date_resolved IS NULL;

-- 3. Date range (expected: 2025-07-01 to 2026-06-01)
SELECT MIN(billing_month), MAX(billing_month) FROM billing;
