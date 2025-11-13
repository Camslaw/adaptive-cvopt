-- per group comparison, sorted numerically
SELECT *
FROM adaptive_compare
ORDER BY
    CASE
        WHEN (payment_type::text) ~ '^[0-9]+$'
            THEN payment_type::int
        ELSE NULL
    END NULLS LAST;

-- summary metrics with inline subquery
SELECT
  ROUND(AVG(cvopt_err), 2)    AS cvopt_mean_err_pct,
  ROUND(MAX(cvopt_err), 2)    AS cvopt_max_err_pct,
  ROUND(AVG(adaptive_err), 2) AS adaptive_mean_err_pct,
  ROUND(MAX(adaptive_err), 2) AS adaptive_max_err_pct
FROM (
  SELECT
    100 * ABS(c.approx_avg - e.exact_avg)/NULLIF(e.exact_avg,0)  AS cvopt_err,
    100 * ABS(a.approx_avg - e.exact_avg)/NULLIF(e.exact_avg,0)  AS adaptive_err
  FROM exact_avg_by_payment e
  LEFT JOIN approx_avg_by_payment_cvopt    c USING (payment_type)
  LEFT JOIN approx_avg_by_payment_adaptive a USING (payment_type)
) x;
