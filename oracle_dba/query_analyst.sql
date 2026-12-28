
WITH branch_quarter AS (
    SELECT
        b.region,
        b.city,
        b.branch_key,
        b.branch_code,
        t.year_number,
        t.quarter_number,

        SUM(NVL(f.transaction_amount, 0))
        + SUM(NVL(f.loan_payment_amount, 0))
            AS total_activity_amount

    FROM fact_bank_activity f

    JOIN dim_time t
        ON f.time_key = t.time_key

    JOIN dim_branch b
        ON f.branch_key = b.branch_key

    WHERE t.year_number = 2026

    GROUP BY
        b.region,
        b.city,
        b.branch_key,
        b.branch_code,
        t.year_number,
        t.quarter_number
)

SELECT
    region,
    city,
    branch_code,
    year_number,
    quarter_number,

    total_activity_amount,

    RANK() OVER (
        PARTITION BY region, quarter_number
        ORDER BY total_activity_amount DESC
    ) AS branch_rank,

    SUM(total_activity_amount) OVER (
        PARTITION BY branch_key, year_number
        ORDER BY quarter_number
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_amount

FROM branch_quarter

ORDER BY
    region,
    quarter_number,
    branch_rank;
///////////المقارنة ///////////
SELECT
    region,
    COUNT(DISTINCT branch_key) AS branch_count
FROM dim_branch
GROUP BY region
ORDER BY region;
