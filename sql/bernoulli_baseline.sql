SELECT setseed(0.42);

------------------------------------------------------------
-- Clean up old objects
------------------------------------------------------------
DROP VIEW  IF EXISTS approx_avg_by_payment_1p  CASCADE;
DROP VIEW  IF EXISTS approx_avg_by_payment_5p  CASCADE;
DROP VIEW  IF EXISTS approx_avg_by_payment_10p CASCADE;

DROP TABLE IF EXISTS trips_sample_1p_stats     CASCADE;
DROP TABLE IF EXISTS trips_sample_5p_stats     CASCADE;
DROP TABLE IF EXISTS trips_sample_10p_stats    CASCADE;

DROP TABLE IF EXISTS trips_sample_1p           CASCADE;
DROP TABLE IF EXISTS trips_sample_5p           CASCADE;
DROP TABLE IF EXISTS trips_sample_10p          CASCADE;

------------------------------------------------------------
-- Build Bernoulli samples
------------------------------------------------------------
CREATE TABLE trips_sample_1p  AS
SELECT * FROM trips WHERE random() < 0.01;

CREATE TABLE trips_sample_5p  AS
SELECT * FROM trips WHERE random() < 0.05;

CREATE TABLE trips_sample_10p AS
SELECT * FROM trips WHERE random() < 0.10;

CREATE INDEX IF NOT EXISTS trips_sample_1p_payment_idx
  ON trips_sample_1p(payment_type);

CREATE INDEX IF NOT EXISTS trips_sample_5p_payment_idx
  ON trips_sample_5p(payment_type);

CREATE INDEX IF NOT EXISTS trips_sample_10p_payment_idx
  ON trips_sample_10p(payment_type);

------------------------------------------------------------
-- Precompute per-group stats for each sample (offline)
------------------------------------------------------------
CREATE TABLE trips_sample_1p_stats AS
SELECT
  payment_type,
  COUNT(*)::numeric          AS n_sample,
  SUM(total_amount)::numeric AS sum_sample
FROM trips_sample_1p
GROUP BY payment_type;

CREATE TABLE trips_sample_5p_stats AS
SELECT
  payment_type,
  COUNT(*)::numeric          AS n_sample,
  SUM(total_amount)::numeric AS sum_sample
FROM trips_sample_5p
GROUP BY payment_type;

CREATE TABLE trips_sample_10p_stats AS
SELECT
  payment_type,
  COUNT(*)::numeric          AS n_sample,
  SUM(total_amount)::numeric AS sum_sample
FROM trips_sample_10p
GROUP BY payment_type;

------------------------------------------------------------
-- Views: AVG from precomputed stats
------------------------------------------------------------
CREATE OR REPLACE VIEW approx_avg_by_payment_1p AS
SELECT
  payment_type,
  sum_sample / NULLIF(n_sample, 0) AS approx_avg
FROM trips_sample_1p_stats;

CREATE OR REPLACE VIEW approx_avg_by_payment_5p AS
SELECT
  payment_type,
  sum_sample / NULLIF(n_sample, 0) AS approx_avg
FROM trips_sample_5p_stats;

CREATE OR REPLACE VIEW approx_avg_by_payment_10p AS
SELECT
  payment_type,
  sum_sample / NULLIF(n_sample, 0) AS approx_avg
FROM trips_sample_10p_stats;

------------------------------------------------------------
-- Per-group relative error vs exact
------------------------------------------------------------
SELECT '1%' AS sample, e.payment_type, e.exact_avg, a.approx_avg,
       ROUND(100 * ABS(a.approx_avg - e.exact_avg)/NULLIF(e.exact_avg,0), 2) AS rel_error_pct
FROM exact_avg_by_payment e JOIN approx_avg_by_payment_1p a USING (payment_type)
UNION ALL
SELECT '5%', e.payment_type, e.exact_avg, a.approx_avg,
       ROUND(100 * ABS(a.approx_avg - e.exact_avg)/NULLIF(e.exact_avg,0), 2)
FROM exact_avg_by_payment e JOIN approx_avg_by_payment_5p a USING (payment_type)
UNION ALL
SELECT '10%', e.payment_type, e.exact_avg, a.approx_avg,
       ROUND(100 * ABS(a.approx_avg - e.exact_avg)/NULLIF(e.exact_avg,0), 2)
FROM exact_avg_by_payment e JOIN approx_avg_by_payment_10p a USING (payment_type)
ORDER BY sample, payment_type;

------------------------------------------------------------
-- Summary metrics per rate
------------------------------------------------------------
WITH errs AS (
  SELECT '1%' AS sample, 100 * ABS(a.approx_avg - e.exact_avg)/NULLIF(e.exact_avg,0) AS rel_err
  FROM exact_avg_by_payment e JOIN approx_avg_by_payment_1p a USING (payment_type)
  UNION ALL
  SELECT '5%', 100 * ABS(a.approx_avg - e.exact_avg)/NULLIF(e.exact_avg,0)
  FROM exact_avg_by_payment e JOIN approx_avg_by_payment_5p a USING (payment_type)
  UNION ALL
  SELECT '10%', 100 * ABS(a.approx_avg - e.exact_avg)/NULLIF(e.exact_avg,0)
  FROM exact_avg_by_payment e JOIN approx_avg_by_payment_10p a USING (payment_type)
)
SELECT sample,
       ROUND(AVG(rel_err),2) AS mean_rel_err_pct,
       ROUND(MAX(rel_err),2) AS max_rel_err_pct
FROM errs
GROUP BY sample
ORDER BY (regexp_replace(sample, '[^0-9]', '', 'g'))::int;
