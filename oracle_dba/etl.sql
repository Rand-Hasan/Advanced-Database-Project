INSERT INTO dim_time (time_key, full_date, day_of_month, day_name, day_of_week, week_of_year,                      
                        month_number, month_name, quarter_number, quarter_name,                     
                        year_number, year_quarter, year_month)
SELECT TO_NUMBER(TO_CHAR(d,'YYYYMMDD')), d,      
     TO_NUMBER(TO_CHAR(d,'DD')),      
     TRIM(TO_CHAR(d,'Day','NLS_DATE_LANGUAGE=ENGLISH')),    
     d - TRUNC(d,'IW') + 1,       TO_NUMBER(TO_CHAR(d,'IW')),       
     TO_NUMBER(TO_CHAR(d,'MM')),       
     TRIM(TO_CHAR(d,'Month','NLS_DATE_LANGUAGE=ENGLISH')),      
     TO_NUMBER(TO_CHAR(d,'Q')),       'Q'||TO_CHAR(d,'Q'),      
     TO_NUMBER(TO_CHAR(d,'YYYY')),     
     TO_CHAR(d,'YYYY')||'-Q'||TO_CHAR(d,'Q'),     
     TO_CHAR(d,'YYYY-MM')FROM  (SELECT DATE '2024-01-01' + LEVEL - 1 AS d FROM dual CONNECT BY LEVEL <= 1461);
     

INSERT INTO dim_branch (branch_id, branch_code, address, city, region)
SELECT branch_id, branch_code, address,       
    TRIM(REGEXP_SUBSTR(address, '[^,]+', 1, 2)),    
    TRIM(REGEXP_SUBSTR(address, '[^,]+', 1, 1))
FROM   branch;


INSERT INTO dim_customer (customer_id, full_name, date_of_birth, age_group)
SELECT customer_id, first_name||' '||last_name, date_of_birth,     
    CASE WHEN age < 18 THEN 'Under 18'           
        WHEN age < 26 THEN '18-25'          
        WHEN age < 36 THEN '26-35'           
        WHEN age < 46 THEN '36-45'           
        WHEN age < 61 THEN '46-60'           
        ELSE '60+' END 
FROM  (SELECT c.*, TRUNC(MONTHS_BETWEEN(SYSDATE, date_of_birth) / 12) AS age FROM customer c);


INSERT INTO dim_account (account_id, account_number, account_type, opening_date)
SELECT account_id, account_number, account_type, opening_date FROM account;
COMMIT;


INSERT INTO fact_bank_activity(time_key, branch_key, customer_key, account_key, activity_type, source_id,   
            transaction_amount, transaction_count, loan_payment_amount, 
            late_payment_count, late_fee)
SELECT TO_NUMBER(TO_CHAR(t.transaction_date,'YYYYMMDD')),  
        db.branch_key, dc.customer_key, da.account_key,      
        t.transaction_type, t.transaction_id,      
        t.amount, 1, 0, 0, 0 
FROM   transactions t JOIN   account a    
        ON a.account_id = t.sender_account_id 
        JOIN   dim_branch db  ON db.branch_id = a.branch_id 
        JOIN   dim_account da ON da.account_id = a.account_id AND da.is_current = 'Y'JOIN  (SELECT account_id, customer_id       
FROM  (SELECT account_id, customer_id,                     
        ROW_NUMBER() OVER (PARTITION BY account_id         
        ORDER BY ownership_share DESC, customer_id) rn        
FROM customer_account)      
    WHERE rn = 1) po ON po.account_id = a.account_id JOIN   dim_customer dc ON dc.customer_id = po.customer_id AND dc.is_current = 'Y';
    

INSERT INTO fact_bank_activity  (time_key, branch_key, customer_key, account_key, activity_type, source_id, 
                transaction_amount, transaction_count, loan_payment_amount, late_payment_count, late_fee)
SELECT TO_NUMBER(TO_CHAR(p.payment_date,'YYYYMMDD')),      
                db.branch_key, dc.customer_key, da.account_key,  
                'LOAN_PAYMENT', p.payment_id,       
                0, 0, p.payment_amount,     
                CASE WHEN p.payment_status = 'LATE' THEN 1 ELSE 0 END,     
                NVL(p.late_fee, 0)FROM   loan_payment p JOIN   account a      
                    ON a.account_id = p.account_id 
JOIN   dim_branch db   ON db.branch_id = a.branch_id JOIN  
                dim_account da  ON da.account_id = a.account_id  
                AND da.is_current = 'Y'JOIN   dim_customer dc ON dc.customer_id = p.customer_id AND dc.is_current = 'Y';
COMMIT;


SELECT t.year_quarter, b.region, c.age_group, a.account_type,      
    SUM(f.transaction_amount) AS total_transactions,
    SUM(f.late_fee)          AS total_late_fees
FROM   fact_bank_activity f JOIN   dim_time     t ON t.time_key     = f.time_key 
    JOIN   dim_branch   b ON b.branch_key   = f.branch_key 
    JOIN   dim_customer c ON c.customer_key = f.customer_key 
    JOIN   dim_account  a ON a.account_key  = f.account_key GROUP  BY t.year_quarter, b.region, c.age_group, a.account_type ORDER  BY t.year_quarter, b.region;