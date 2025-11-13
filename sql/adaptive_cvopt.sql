SELECT setseed(0.42);
ANALYZE public.trips;

-- clean
DROP VIEW  IF EXISTS public.adaptive_compare               CASCADE;
DROP VIEW  IF EXISTS public.approx_avg_by_payment_adaptive CASCADE;
DROP VIEW  IF EXISTS public.approx_avg_by_payment_cvopt    CASCADE;

DROP TABLE IF EXISTS public.adapt_bodies_cvopt CASCADE;
DROP TABLE IF EXISTS public.adapt_tails       CASCADE;
DROP TABLE IF EXISTS public.adapt_bodies      CASCADE;
DROP TABLE IF EXISTS public.p99_by_group      CASCADE;
DROP TABLE IF EXISTS public.trips_cvopt_sample CASCADE;

-- exact baseline view
CREATE OR REPLACE VIEW public.exact_avg_by_payment AS
SELECT payment_type, AVG(total_amount) AS exact_avg
FROM public.trips
GROUP BY payment_type;

-- cvopt (1%)
CREATE TABLE public.trips_cvopt_sample AS
WITH grp AS (
  SELECT payment_type,
         AVG(total_amount)         AS mean_val,
         STDDEV_SAMP(total_amount) AS sd_val
  FROM public.trips
  GROUP BY payment_type
),
alloc AS (
  SELECT payment_type,
         GREATEST(
           1,
           ROUND(
             0.01 * (SELECT COUNT(*) FROM public.trips) *
             ((sd_val / NULLIF(mean_val,0))::numeric) /
             NULLIF(SUM(sd_val / NULLIF(mean_val,0)) OVER (), 0)
           )
         )::int AS n_i
  FROM grp
),
trips_rand AS (
  SELECT t.*, random() AS r
  FROM public.trips t
),
ranked AS (
  SELECT tr.*,
         ROW_NUMBER() OVER (PARTITION BY tr.payment_type ORDER BY tr.r) AS rn
  FROM trips_rand tr
)
SELECT r.*
FROM ranked r
JOIN alloc a USING (payment_type)
WHERE r.rn <= a.n_i;

CREATE INDEX IF NOT EXISTS trips_cvopt_payment_idx
  ON public.trips_cvopt_sample(payment_type);

CREATE OR REPLACE VIEW public.approx_avg_by_payment_cvopt AS
SELECT payment_type, AVG(total_amount) AS approx_avg
FROM public.trips_cvopt_sample
GROUP BY payment_type;

-- adaptive split. p99 tails exact and ratio on bodies
CREATE TABLE public.p99_by_group AS
SELECT payment_type,
       percentile_cont(0.99) WITHIN GROUP (ORDER BY total_amount) AS p99
FROM public.trips
GROUP BY payment_type;

CREATE TABLE public.adapt_bodies AS
SELECT t.*
FROM public.trips t
JOIN public.p99_by_group p USING (payment_type)
WHERE t.total_amount < p.p99;

CREATE TABLE public.adapt_tails AS
SELECT t.*
FROM public.trips t
JOIN public.p99_by_group p USING (payment_type)
WHERE t.total_amount >= p.p99;

CREATE TABLE public.adapt_bodies_cvopt AS
SELECT s.*
FROM public.trips_cvopt_sample s
JOIN public.p99_by_group p USING (payment_type)
WHERE s.total_amount < p.p99;

CREATE OR REPLACE VIEW public.approx_avg_by_payment_adaptive AS
WITH pergrp AS (
  SELECT
    b.payment_type,
    COUNT(*)::numeric AS n_body,
    COALESCE((SELECT COUNT(*)::numeric FROM public.adapt_tails t WHERE t.payment_type=b.payment_type),0) AS n_tail,
    COALESCE((SELECT SUM(total_amount)::numeric FROM public.adapt_tails t WHERE t.payment_type=b.payment_type),0) AS sum_tail,
    COALESCE((SELECT COUNT(*)::numeric FROM public.adapt_bodies_cvopt s WHERE s.payment_type=b.payment_type),0) AS n_body_s,
    COALESCE((SELECT SUM(total_amount)::numeric FROM public.adapt_bodies_cvopt s WHERE s.payment_type=b.payment_type),0) AS sum_body_s
  FROM public.adapt_bodies b
  GROUP BY b.payment_type
)
SELECT
  payment_type,
  (
    COALESCE(sum_tail,0)
    + CASE WHEN n_body_s > 0 THEN sum_body_s * (n_body / n_body_s) ELSE 0 END
  ) / NULLIF(n_body + n_tail, 0) AS approx_avg
FROM pergrp;

-- final comparison view expected by compare_average.sql
CREATE OR REPLACE VIEW public.adaptive_compare AS
SELECT
  e.payment_type,
  e.exact_avg,
  c.approx_avg AS cvopt_avg,
  a.approx_avg AS adaptive_avg,
  ROUND(100 * ABS(c.approx_avg - e.exact_avg)/NULLIF(e.exact_avg,0), 2) AS cvopt_rel_err_pct,
  ROUND(100 * ABS(a.approx_avg - e.exact_avg)/NULLIF(e.exact_avg,0), 2) AS adaptive_rel_err_pct
FROM public.exact_avg_by_payment e
LEFT JOIN public.approx_avg_by_payment_cvopt    c USING (payment_type)
LEFT JOIN public.approx_avg_by_payment_adaptive a USING (payment_type)
ORDER BY e.payment_type;
