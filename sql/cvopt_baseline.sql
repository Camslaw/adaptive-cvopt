SELECT setseed(0.42);
ANALYZE trips;

DROP VIEW  IF EXISTS approx_avg_by_payment_cvopt CASCADE;
DROP TABLE IF EXISTS trips_cvopt_sample;

-- build the stratified sample
CREATE TABLE trips_cvopt_sample AS
WITH
grp AS (
  SELECT
    payment_type,
    AVG(total_amount)         AS mean_val,
    STDDEV_SAMP(total_amount) AS sd_val
  FROM trips
  GROUP BY payment_type
),
alloc AS (
  SELECT
    payment_type,
    GREATEST(
      1,
      ROUND(
        0.01 * (SELECT COUNT(*) FROM trips) *
        ((sd_val / NULLIF(mean_val,0))::numeric) /
        NULLIF(SUM(sd_val / NULLIF(mean_val,0)) OVER (), 0)
      )
    )::int AS n_i
  FROM grp
),
trips_rand AS (
  SELECT t.*, random() AS r
  FROM trips t
),
ranked AS (
  SELECT
    tr.*,
    ROW_NUMBER() OVER (PARTITION BY tr.payment_type ORDER BY tr.r) AS rn
  FROM trips_rand tr
)
SELECT r.*
FROM ranked r
JOIN alloc a USING (payment_type)
WHERE r.rn <= a.n_i;

CREATE INDEX IF NOT EXISTS trips_cvopt_payment_idx
  ON trips_cvopt_sample(payment_type);

-- view creation and evaluation
CREATE OR REPLACE VIEW approx_avg_by_payment_cvopt AS
SELECT payment_type, AVG(total_amount) AS approx_avg
FROM trips_cvopt_sample
GROUP BY payment_type;

-- per group errors
SELECT e.payment_type,
       e.exact_avg,
       c.approx_avg,
       ROUND(100 * ABS(c.approx_avg - e.exact_avg)/NULLIF(e.exact_avg,0), 2) AS rel_error_pct
FROM exact_avg_by_payment e
JOIN approx_avg_by_payment_cvopt c USING (payment_type)
ORDER BY e.payment_type;

-- summary
SELECT
  ROUND(AVG(rel_error_pct), 2) AS mean_rel_error_pct,
  ROUND(MAX(rel_error_pct), 2) AS max_rel_error_pct
FROM (
  SELECT 100 * ABS(c.approx_avg - e.exact_avg)/NULLIF(e.exact_avg,0) AS rel_error_pct
  FROM exact_avg_by_payment e
  JOIN approx_avg_by_payment_cvopt c USING (payment_type)
) x;
