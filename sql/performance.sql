EXPLAIN (ANALYZE, FORMAT TEXT)
SELECT payment_type, exact_avg
FROM exact_avg_by_payment;

-- 1% Bernoulli (from precomputed stats)
EXPLAIN (ANALYZE, FORMAT TEXT)
SELECT payment_type, approx_avg
FROM approx_avg_by_payment_1p;

-- 5% Bernoulli
EXPLAIN (ANALYZE, FORMAT TEXT)
SELECT payment_type, approx_avg
FROM approx_avg_by_payment_5p;

-- 10% Bernoulli
EXPLAIN (ANALYZE, FORMAT TEXT)
SELECT payment_type, approx_avg
FROM approx_avg_by_payment_10p;

-- CVOPT (stats-based)
EXPLAIN (ANALYZE, FORMAT TEXT)
SELECT payment_type, approx_avg
FROM approx_avg_by_payment_cvopt;

-- Adaptive CVOPT (stats-based)
EXPLAIN (ANALYZE, FORMAT TEXT)
SELECT payment_type, approx_avg
FROM public.approx_avg_by_payment_adaptive;
