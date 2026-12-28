CREATE TABLE dim_time (  
    time_key       NUMBER(8)    NOT NULL,
    full_date      DATE         NOT NULL,  
    day_of_month   NUMBER(2)    NOT NULL,  
    day_name       VARCHAR2(10) NOT NULL, 
    day_of_week    NUMBER(1)    NOT NULL,   
    week_of_year   NUMBER(2)    NOT NULL,   
    month_number   NUMBER(2)    NOT NULL, 
    month_name     VARCHAR2(10) NOT NULL,  
    quarter_number NUMBER(1)    NOT NULL,  
    quarter_name   VARCHAR2(2)  NOT NULL,   
    year_number    NUMBER(4)    NOT NULL,  
    year_quarter   VARCHAR2(7)  NOT NULL,   
    year_month     VARCHAR2(7)  NOT NULL,   
    CONSTRAINT pk_dim_time PRIMARY KEY (time_key), 
    CONSTRAINT uq_dim_time_date UNIQUE (full_date),  
    CONSTRAINT ck_dim_time_q CHECK (quarter_number BETWEEN 1 AND 4)
);

CREATE TABLE dim_account ( 
    account_key    NUMBER       NOT NULL,
    account_id     NUMBER       NOT NULL,
    account_number VARCHAR2(20) NOT NULL, 
    account_type   VARCHAR2(20) NOT NULL, 
    opening_date   DATE,  
    effective_from DATE         DEFAULT SYSDATE NOT NULL, 
    effective_to   DATE         DEFAULT DATE '9999-12-31' NOT NULL, 
    is_current     CHAR(1)      DEFAULT 'Y' NOT NULL,  
    CONSTRAINT pk_dim_account PRIMARY KEY (account_key), 
    CONSTRAINT ck_dim_acc_cur CHECK (is_current IN ('Y','N'))
);

CREATE SEQUENCE seq_account_key START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER trg_account_key
    BEFORE INSERT ON dim_account
    FOR EACH ROW
    WHEN (NEW.account_key IS NULL)
    BEGIN
        SELECT seq_account_key.NEXTVAL INTO :NEW.account_key FROM dual;
END;
/

CREATE TABLE dim_branch ( 
    branch_key  NUMBER        NOT NULL, 
    branch_id   NUMBER        NOT NULL,  
    branch_code VARCHAR2(10)  NOT NULL,  
    address     VARCHAR2(200),  city       
    VARCHAR2(50), 
    region      VARCHAR2(50),  
    CONSTRAINT pk_dim_branch PRIMARY KEY (branch_key), 
    CONSTRAINT uq_dim_branch_bk UNIQUE (branch_id)
);

CREATE SEQUENCE seq_branch_key START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER trg_branch_key
    BEFORE INSERT ON dim_branch
    FOR EACH ROW
    WHEN (NEW.branch_key IS NULL)
    BEGIN
        SELECT seq_branch_key.NEXTVAL INTO :NEW.branch_key FROM dual;
END;
/

CREATE TABLE dim_customer ( 
    customer_key   NUMBER       NOT NULL,  
    customer_id    NUMBER       NOT NULL,  
    full_name      VARCHAR2(101), 
    date_of_birth  DATE,  
    age_group      VARCHAR2(10) NOT NULL,  
    effective_from DATE    DEFAULT SYSDATE NOT NULL,  
    effective_to   DATE    DEFAULT DATE '9999-12-31' NOT NULL,  
    is_current     CHAR(1) DEFAULT 'Y' NOT NULL, 
    CONSTRAINT pk_dim_customer PRIMARY KEY (customer_key),  
    CONSTRAINT ck_dim_cust_cur CHECK (is_current IN ('Y','N'))
);

CREATE SEQUENCE seq_customer_key START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER trg_customer_key
    BEFORE INSERT ON dim_customer
    FOR EACH ROW
    WHEN (NEW.customer_key IS NULL)
    BEGIN
        SELECT seq_customer_key.NEXTVAL INTO :NEW.customer_key FROM dual;
END;
/

CREATE TABLE fact_bank_activity ( 
    time_key            NUMBER(8)    NOT NULL, 
    branch_key          NUMBER       NOT NULL, 
    customer_key        NUMBER       NOT NULL,  
    account_key         NUMBER       NOT NULL, 
    activity_type       VARCHAR2(12) NOT NULL,
    source_id           NUMBER       NOT NULL,  
    transaction_amount  NUMBER(15,2) DEFAULT 0 NOT NULL,  
    transaction_count   NUMBER(1)    DEFAULT 0 NOT NULL,
    loan_payment_amount NUMBER(15,2) DEFAULT 0 NOT NULL,
    late_payment_count  NUMBER(1)    DEFAULT 0 NOT NULL, 
    late_fee            NUMBER(15,2) DEFAULT 0 NOT NULL, 
    CONSTRAINT pk_fact_bank_activity PRIMARY KEY (time_key, branch_key, activity_type, source_id)    USING INDEX LOCAL, 
    CONSTRAINT ck_fact_type CHECK (activity_type IN ('DEPOSIT','WITHDRAWAL','TRANSFER','LOAN_PAYMENT')), 
    CONSTRAINT fk_fact_time     FOREIGN KEY (time_key)     REFERENCES dim_time (time_key),
    CONSTRAINT fk_fact_branch   FOREIGN KEY (branch_key)   REFERENCES dim_branch (branch_key),  
    CONSTRAINT fk_fact_customer FOREIGN KEY (customer_key) REFERENCES dim_customer (customer_key), 
    CONSTRAINT fk_fact_account  FOREIGN KEY (account_key)  REFERENCES dim_account (account_key))PARTITION BY RANGE (time_key)
        SUBPARTITION BY HASH (branch_key) SUBPARTITIONS 4(  
            PARTITION p_2024_q1 VALUES LESS THAN (20240401),
            PARTITION p_2024_q2 VALUES LESS THAN (20240701), 
            PARTITION p_2024_q3 VALUES LESS THAN (20241001),  
            PARTITION p_2024_q4 VALUES LESS THAN (20250101), 
            PARTITION p_2025_q1 VALUES LESS THAN (20250401), 
            PARTITION p_2025_q2 VALUES LESS THAN (20250701), 
            PARTITION p_2025_q3 VALUES LESS THAN (20251001), 
            PARTITION p_2025_q4 VALUES LESS THAN (20260101), 
            PARTITION p_2026_q1 VALUES LESS THAN (20260401), 
            PARTITION p_2026_q2 VALUES LESS THAN (20260701), 
            PARTITION p_2026_q3 VALUES LESS THAN (20261001), 
            PARTITION p_2026_q4 VALUES LESS THAN (20270101), 
            PARTITION p_2027_q1 VALUES LESS THAN (20270401), 
            PARTITION p_2027_q2 VALUES LESS THAN (20270701), 
            PARTITION p_2027_q3 VALUES LESS THAN (20271001), 
            PARTITION p_2027_q4 VALUES LESS THAN (20280101),  
            PARTITION p_max     VALUES LESS THAN (MAXVALUE)
);

CREATE BITMAP INDEX bix_fba_branch   ON fact_bank_activity (branch_key)   LOCAL;
CREATE BITMAP INDEX bix_fba_customer ON fact_bank_activity (customer_key) LOCAL;
CREATE BITMAP INDEX bix_fba_account  ON fact_bank_activity (account_key)  LOCAL;
CREATE BITMAP INDEX bix_fba_type     ON fact_bank_activity (activity_type) LOCAL;



