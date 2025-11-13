-- compare cvopt vs adaptive cvopt by all payment types
SELECT
    payment_type,
    cvopt_rel_err_pct,
    adaptive_rel_err_pct
FROM public.adaptive_compare
ORDER BY payment_type;
