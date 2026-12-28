CREATE OR REPLACE VIEW V_LOAN_DEFAULT_DATA AS
WITH ranked_accounts AS (
    SELECT
        ca.CUSTOMER_ID,
        a.ACCOUNT_TYPE,
        ROW_NUMBER() OVER (
            PARTITION BY ca.CUSTOMER_ID
            ORDER BY a.OPENING_DATE, a.ACCOUNT_ID
        ) AS RN
    FROM CUSTOMER_ACCOUNT ca
    JOIN ACCOUNT a
        ON ca.ACCOUNT_ID = a.ACCOUNT_ID
),
payment_summary AS (
    SELECT
        LOAN_ID,
        SUM(
            CASE
                WHEN UPPER(TRIM(PAYMENT_STATUS)) = 'LATE'
                THEN 1 ELSE 0
            END
        ) AS LATE_PAYMENT_COUNT
    FROM LOAN_PAYMENT
    GROUP BY LOAN_ID
)
SELECT
    c.CUSTOMER_ID,
    l.LOAN_ID,

    CASE
        WHEN c.DATE_OF_BIRTH IS NULL THEN 'Unknown'
        WHEN MONTHS_BETWEEN(l.APPLICATION_DATE, c.DATE_OF_BIRTH) / 12 < 25
            THEN 'Under_25'
        WHEN MONTHS_BETWEEN(l.APPLICATION_DATE, c.DATE_OF_BIRTH) / 12 < 40
            THEN 'Age_25_39'
        WHEN MONTHS_BETWEEN(l.APPLICATION_DATE, c.DATE_OF_BIRTH) / 12 < 60
            THEN 'Age_40_59'
        ELSE 'Age_60_Plus'
    END AS AGE_GROUP,

    NVL(ra.ACCOUNT_TYPE, 'Unknown') AS ACCOUNT_TYPE,

    CASE
        WHEN EXISTS (
            SELECT 1
            FROM CARD cd
            WHERE cd.CUSTOMER_ID = c.CUSTOMER_ID
              AND UPPER(TRIM(cd.CARD_TYPE)) = 'CREDIT'
        )
        THEN 'Yes'
        ELSE 'No'
    END AS CREDIT_CARD,

    CASE
        WHEN c.MONTHLY_INCOME < 1000 THEN 'Low'
        WHEN c.MONTHLY_INCOME < 2000 THEN 'Medium'
        ELSE 'High'
    END AS INCOME_LEVEL,

    CASE
        WHEN NVL(ps.LATE_PAYMENT_COUNT, 0) > 0 THEN 'Yes'
        ELSE 'No'
    END AS LOAN_DEFAULT

FROM LOAN l
JOIN CUSTOMER c
    ON l.CUSTOMER_ID = c.CUSTOMER_ID
LEFT JOIN ranked_accounts ra
    ON ra.CUSTOMER_ID = c.CUSTOMER_ID
   AND ra.RN = 1
LEFT JOIN payment_summary ps
    ON ps.LOAN_ID = l.LOAN_ID
WHERE UPPER(TRIM(l.APPROVAL_STATUS)) = 'APPROVED';