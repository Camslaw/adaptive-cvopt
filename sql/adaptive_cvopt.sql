SELECT setseed(0.42);
ANALYZE public.trips;

-- clean
DROP VIEW  IF EXISTS public.adaptive_compare               CASCADE;
DROP VIEW  IF EXISTS public.approx_avg_by_payment_adaptive CASCADE;

DROP TABLE IF EXISTS public.adapt_bodies_cvopt CASCADE;
DROP TABLE IF EXISTS public.adapt_tails       CASCADE;
DROP TABLE IF EXISTS public.adapt_bodies      CASCADE;
DROP TABLE IF EXISTS public.p99_by_group      CASCADE;

------------------------------------------------------------
-- Exact baseline view
------------------------------------------------------------
CREATE OR REPLACE VIEW public.exact_avg_by_payment AS
SELECT payment_type, AVG(total_amount) AS exact_avg
FROM public.trips
GROUP BY payment_type;

------------------------------------------------------------
-- Adaptive split: p99 tails exact + ratio estimator on bodies
------------------------------------------------------------

-- p99 cutoff per payment_type
CREATE TABLE public.p99_by_group AS
SELECT payment_type,
       percentile_cont(0.99) WITHIN GROUP (ORDER BY total_amount) AS p99
FROM public.trips
GROUP BY payment_type;

-- All body records (below p99)
CREATE TABLE public.adapt_bodies AS
SELECT t.*
FROM public.trips t
JOIN public.p99_by_group p USING (payment_type)
WHERE t.total_amount < p.p99;

-- All tail records (>= p99)
CREATE TABLE public.adapt_tails AS
SELECT t.*
FROM public.trips t
JOIN public.p99_by_group p USING (payment_type)
WHERE t.total_amount >= p.p99;

-- CVOPT sample restricted to bodies
CREATE TABLE public.adapt_bodies_cvopt AS
SELECT s.*
FROM public.trips_cvopt_sample s
JOIN public.p99_by_group p USING (payment_type)
WHERE s.total_amount < p.p99;

-- (optional but helpful) indexes for adaptive tables
CREATE INDEX IF NOT EXISTS adapt_bodies_payment_idx
  ON public.adapt_bodies(payment_type);

CREATE INDEX IF NOT EXISTS adapt_tails_payment_idx
  ON public.adapt_tails(payment_type);

CREATE INDEX IF NOT EXISTS adapt_bodies_cvopt_payment_idx
  ON public.adapt_bodies_cvopt(payment_type);


-- Drop old stats if they exist
DROP TABLE IF EXISTS public.adapt_body_stats       CASCADE;
DROP TABLE IF EXISTS public.adapt_tail_stats       CASCADE;
DROP TABLE IF EXISTS public.adapt_sample_stats     CASCADE;

-- Precompute body counts per group
CREATE TABLE public.adapt_body_stats AS
SELECT
  payment_type,
  COUNT(*)::numeric AS n_body
FROM public.adapt_bodies
GROUP BY payment_type;

-- Precompute tail counts and sums per group
CREATE TABLE public.adapt_tail_stats AS
SELECT
  payment_type,
  COUNT(*)::numeric           AS n_tail,
  SUM(total_amount)::numeric  AS sum_tail
FROM public.adapt_tails
GROUP BY payment_type;

-- Precompute sample stats per group
CREATE TABLE public.adapt_sample_stats AS
SELECT
  payment_type,
  COUNT(*)::numeric           AS n_body_s,
  SUM(total_amount)::numeric  AS sum_body_s
FROM public.adapt_bodies_cvopt
GROUP BY payment_type;

------------------------------------------------------------
-- Faster aggregation: avoid correlated subqueries
------------------------------------------------------------
CREATE OR REPLACE VIEW public.approx_avg_by_payment_adaptive AS
WITH pergrp AS (
  SELECT
    COALESCE(b.payment_type, t.payment_type, s.payment_type) AS payment_type,
    COALESCE(b.n_body,    0) AS n_body,
    COALESCE(t.n_tail,    0) AS n_tail,
    COALESCE(t.sum_tail,  0) AS sum_tail,
    COALESCE(s.n_body_s,  0) AS n_body_s,
    COALESCE(s.sum_body_s,0) AS sum_body_s
  FROM public.adapt_body_stats   b
  FULL OUTER JOIN public.adapt_tail_stats   t USING (payment_type)
  FULL OUTER JOIN public.adapt_sample_stats s USING (payment_type)
)
SELECT
  payment_type,
  (
    sum_tail
    + CASE
        WHEN n_body_s > 0
        THEN sum_body_s * (n_body / n_body_s)
        ELSE 0
      END
  ) / NULLIF(n_body + n_tail, 0) AS approx_avg
FROM pergrp;

------------------------------------------------------------
-- Final comparison view (used by compare_average.sql)
------------------------------------------------------------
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

------------------------------------------------------------
-- Summary error metrics (like Bernoulli / CVOPT)
------------------------------------------------------------
SELECT
  ROUND(AVG(adaptive_rel_err_pct), 2) AS adaptive_mean_rel_err_pct,
  ROUND(MAX(adaptive_rel_err_pct), 2) AS adaptive_max_rel_err_pct
FROM public.adaptive_compare;
