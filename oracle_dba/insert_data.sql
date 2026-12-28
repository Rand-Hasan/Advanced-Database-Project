INSERT INTO branch (branch_id, branch_code, address, phone) VALUES (1,'DM01','Damascus, Damascus City, Mazzeh St 12','0112345601');
INSERT INTO branch (branch_id, branch_code, address, phone) VALUES (2,'AL01','Aleppo, Aleppo City, Azizieh St 5','0212345602');
INSERT INTO branch (branch_id, branch_code, address, phone) VALUES (3,'HM01','Homs, Homs City, Hamra St 8','0312345603');
INSERT INTO branch (branch_id, branch_code, address, phone) VALUES (4,'LT01','Latakia, Latakia City, Corniche St 3','0412345604');


INSERT INTO external_customer (first_name, last_name, bank_name, iban_number, account_number)VALUES ('Omar','Haddad','Other Bank A','SY00OTHR0000000000000001','900001');
INSERT INTO external_customer (first_name, last_name, bank_name, iban_number, account_number)VALUES ('Lina','Saleh','Other Bank B','SY00OTHR0000000000000002','900002');

INSERT INTO employee (first_name, last_name, position, branch_id)SELECT 'Emp'||LEVEL, 'Staff'||LEVEL,       
    CASE MOD(LEVEL,3) WHEN 0 THEN 'Manager' WHEN 1 
        THEN 'Teller' ELSE 'Clerk' END,     
        MOD(LEVEL,4) + 1 
    FROM dual CONNECT BY LEVEL <= 12;


INSERT INTO customer (first_name, last_name, date_of_birth, address, phone, email)
SELECT 'Name'||LEVEL, 'Family'||LEVEL,     
    DATE '1960-01-01' + TRUNC(DBMS_RANDOM.VALUE(0, 17000)),    
    'City'||MOD(LEVEL,5)||', Street '||LEVEL,     
    '09'||LPAD(TRUNC(DBMS_RANDOM.VALUE(0, 99999999)), 8, '0'),      
    'user'||LEVEL||'@mail.com'
FROM dual CONNECT BY LEVEL <= 200;


INSERT INTO account (account_number, account_type, balance, opening_date, branch_id)
SELECT 'AC'||LPAD(LEVEL, 8, '0'),     
    CASE MOD(LEVEL,3) WHEN 0 THEN 'SAVINGS' WHEN 1 THEN 'CHECKING' ELSE 'BUSINESS' END,   
    ROUND(DBMS_RANDOM.VALUE(500, 50000), 2),     
    SYSDATE - TRUNC(DBMS_RANDOM.VALUE(100, 2000)),     
    MOD(LEVEL,4) + 1 
FROM dual CONNECT BY LEVEL <= 300;

INSERT INTO customer_account (customer_id, account_id, ownership_share)
SELECT c.customer_id, a.account_id, 100 FROM  (SELECT customer_id, ROW_NUMBER() OVER (ORDER BY customer_id) rn FROM customer) c 
JOIN  (SELECT account_id,  ROW_NUMBER() OVER (ORDER BY account_id)  rn FROM account)  a  ON  c.rn = MOD(a.rn - 1, 200) + 1;

INSERT INTO card (card_number, card_type, expiration_date, cvv_code, issue_date, card_status, account_id, customer_id)
SELECT '4000'||LPAD(ROWNUM, 12, '0'),      
    CASE MOD(ROWNUM,2) WHEN 0 THEN 'DEBIT' ELSE 'CREDIT' END,     
    ADD_MONTHS(SYSDATE, 36),       
    LPAD(TRUNC(DBMS_RANDOM.VALUE(0, 1000)), 3, '0'),      
    ADD_MONTHS(SYSDATE, -12),       'ACTIVE',      
    ca.account_id, ca.customer_id FROM customer_account ca WHERE ROWNUM <= 150;
    
    
INSERT INTO loan (loan_amount, interest_rate, term, application_date, approval_status, customer_id)
SELECT ROUND(DBMS_RANDOM.VALUE(1000, 50000), -2),       
    ROUND(DBMS_RANDOM.VALUE(3, 12), 2),       
    12 * TRUNC(DBMS_RANDOM.VALUE(1, 6)),      
    SYSDATE - TRUNC(DBMS_RANDOM.VALUE(120, 900)), 'APPROVED',      
    customer_id FROM customer WHERE customer_id <= 60;
    
    
INSERT INTO loan_payment (loan_id, customer_id, account_id, payment_date, payment_amount,   
    remaining_balance, payment_status, late_fee, account_cut_off_date)
SELECT l.loan_id, l.customer_id, ca.account_id,      
    ADD_MONTHS(l.application_date, n.k),       
    ROUND(l.loan_amount / l.term, 2),      
    ROUND(l.loan_amount - n.k * (l.loan_amount / l.term), 2),      
    CASE WHEN MOD(l.loan_id,5) = 0 AND n.k = 3 THEN 'LATE' ELSE 'PAID' END,      
    CASE WHEN MOD(l.loan_id,5) = 0 AND n.k = 3 THEN ROUND(l.loan_amount / l.term * 0.05, 2) END,      
    LAST_DAY(ADD_MONTHS(l.application_date, n.k))FROM loan l
        JOIN (SELECT LEVEL k FROM dual CONNECT BY LEVEL <= 3) n ON 1 = 1 JOIN (SELECT customer_id, MIN(account_id) account_id  
        FROM customer_account GROUP BY customer_id) ca  ON ca.customer_id = l.customer_id;
        
INSERT INTO transactions (transaction_date, transaction_type, amount, description,             
        sender_account_id, receiver_account_id)
SELECT SYSDATE - TRUNC(DBMS_RANDOM.VALUE(0, 700)),       
        t, ROUND(DBMS_RANDOM.VALUE(10, 2000), 2), 'Generated '||t, s,       
        CASE WHEN t = 'TRANSFER'       
            THEN 1601 + MOD(s - 1601 + 1 + TRUNC(DBMS_RANDOM.VALUE(0, 299)), 300) END 
        FROM  (SELECT ROWNUM rn,             
            CASE MOD(LEVEL,3) WHEN 0
                THEN 'DEPOSIT' WHEN 1 THEN 'WITHDRAWAL' ELSE 'TRANSFER' END t,      
            1601 + TRUNC(DBMS_RANDOM.VALUE(0, 300)) s       
        FROM dual CONNECT BY LEVEL <= 1000);
        
