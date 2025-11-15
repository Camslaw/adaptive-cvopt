-- Compare 1% Bernoulli, CVOPT, and Adaptive CVOPT by payment type
WITH bern_1p AS (
    SELECT
        payment_type,
        100 * ABS(a.approx_avg - e.exact_avg) / NULLIF(e.exact_avg, 0) AS bern_1p_rel_err_pct
    FROM exact_avg_by_payment e
    JOIN approx_avg_by_payment_1p a USING (payment_type)
)
SELECT
    e.payment_type,
    b.bern_1p_rel_err_pct,
    c.cvopt_rel_err_pct,
    a.adaptive_rel_err_pct
FROM public.adaptive_compare a
JOIN public.adaptive_compare c USING (payment_type)   -- cvopt_rel_err_pct lives here
JOIN bern_1p b USING (payment_type)
JOIN exact_avg_by_payment e USING (payment_type)
ORDER BY e.payment_type;
