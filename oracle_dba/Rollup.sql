SELECT
    CASE
        WHEN GROUPING(b.region) = 1
        THEN 'ALL REGIONS'
        ELSE b.region
    END AS region,

    CASE
        WHEN GROUPING(b.city) = 1
        THEN 'ALL CITIES'
        ELSE b.city
    END AS city,

    CASE
        WHEN GROUPING(t.quarter_number) = 1
        THEN 'ALL QUARTERS'
        ELSE 'Q' || t.quarter_number
    END AS quarter,

    SUM(f.transaction_amount) AS total_transaction_amount,
    SUM(f.transaction_count) AS total_transaction_count,
    SUM(f.loan_payment_amount) AS total_loan_payment_amount,
    SUM(f.late_payment_count) AS total_late_payment_count,
    SUM(f.late_fee) AS total_late_fee

FROM fact_bank_activity f

JOIN dim_time t
    ON f.time_key = t.time_key

JOIN dim_branch b
    ON f.branch_key = b.branch_key

WHERE t.year_number = 2026

GROUP BY ROLLUP (
    b.region,
    (b.city, t.quarter_number)
)

ORDER BY
    GROUPING(b.region),
    b.region,
    GROUPING(b.city),
    b.city,
    GROUPING(t.quarter_number),
    t.quarter_number;