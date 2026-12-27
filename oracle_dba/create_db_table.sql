CREATE TABLE branch (
    branch_id    NUMBER NOT NULL ,
    branch_code  VARCHAR2(10)  NOT NULL,
    address      VARCHAR2(200) NOT NULL,
    phone        VARCHAR2(20),
    CONSTRAINT pk_branch      PRIMARY KEY (branch_id),
    CONSTRAINT uq_branch_code UNIQUE (branch_code)
);

CREATE SEQUENCE seq_branch_id START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER trg_branch_bi
    BEFORE INSERT ON branch
    FOR EACH ROW
    WHEN (NEW.branch_id IS NULL)
    BEGIN
        SELECT seq_branch_id.NEXTVAL INTO :NEW.branch_id FROM dual;
END;
/

CREATE TABLE employee (
    employee_id  NUMBER NOT NULL ,
    first_name   VARCHAR2(50) NOT NULL,
    last_name    VARCHAR2(50) NOT NULL,
    position     VARCHAR2(50),
    branch_id    NUMBER NOT NULL ,
    CONSTRAINT pk_employee PRIMARY KEY (employee_id),
    CONSTRAINT fk_emp_branch FOREIGN KEY (branch_id) REFERENCES branch (branch_id)
);

CREATE SEQUENCE seq_employee_id START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER trg_employee_id
    BEFORE INSERT ON employee
    FOR EACH ROW
    WHEN (NEW.employee_id IS NULL)
    BEGIN
        SELECT seq_employee_id.NEXTVAL INTO :NEW.employee_id FROM dual;
END;
/

CREATE TABLE customer ( 
    customer_id    NUMBER NOT NULL, 
    first_name     VARCHAR2(50)  NOT NULL, 
    last_name      VARCHAR2(50)  NOT NULL, 
    date_of_birth  DATE          NOT NULL,  
    address        VARCHAR2(200),  
    phone          VARCHAR2(20),  
    email          VARCHAR2(100), 
    CONSTRAINT pk_customer PRIMARY KEY (customer_id)
);

CREATE SEQUENCE seq_customer_id START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER trg_customer_id
    BEFORE INSERT ON customer
    FOR EACH ROW
    WHEN (NEW.customer_id IS NULL)
    BEGIN
        SELECT seq_customer_id.NEXTVAL INTO :NEW.customer_id FROM dual;
END;
/

CREATE TABLE external_customer ( 
    ecustomer_id   NUMBER  NOT NULL,  
    first_name     VARCHAR2(50) NOT NULL,  
    last_name      VARCHAR2(50) NOT NULL,  
    bank_name      VARCHAR2(100),
    iban_number    VARCHAR2(34), 
    account_number VARCHAR2(30),  
    CONSTRAINT pk_ext_customer PRIMARY KEY (ecustomer_id)
);

CREATE SEQUENCE seq_ecustomer_id START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER trg_ecustomer_id
    BEFORE INSERT ON external_customer
    FOR EACH ROW
    WHEN (NEW.ecustomer_id IS NULL)
    BEGIN
        SELECT seq_ecustomer_id.NEXTVAL INTO :NEW.ecustomer_id FROM dual;
END;
/

CREATE TABLE account (  
    account_id     NUMBER  NOT NULL , 
    account_number VARCHAR2(20) NOT NULL,  
    account_type   VARCHAR2(20) NOT NULL,  
    balance        NUMBER(15,2) DEFAULT 0 NOT NULL,  
    opening_date   DATE DEFAULT SYSDATE NOT NULL,  
    branch_id      NUMBER NOT NULL,  
    CONSTRAINT pk_account PRIMARY KEY (account_id),  
    CONSTRAINT uq_account_number UNIQUE (account_number),  
    CONSTRAINT ck_account_balance CHECK (balance >= 0),  
    CONSTRAINT fk_acc_branch FOREIGN KEY (branch_id) REFERENCES branch (branch_id)
);

CREATE SEQUENCE seq_account_id START WITH 1001 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER trg_account_id
    BEFORE INSERT ON account
    FOR EACH ROW
    WHEN (NEW.account_id IS NULL)
    BEGIN
        SELECT seq_account_id.NEXTVAL INTO :NEW.account_id FROM dual;
END;
/

CREATE TABLE customer_account ( 
    customer_id     NUMBER NOT NULL, 
    account_id      NUMBER NOT NULL,  
    ownership_share NUMBER(5,2) DEFAULT 100 NOT NULL,      
    CONSTRAINT fk_ca_customer FOREIGN KEY (customer_id) REFERENCES customer (customer_id),  
    CONSTRAINT fk_ca_account  FOREIGN KEY (account_id)  REFERENCES account (account_id)
);


CREATE TABLE card (  
    card_id         NUMBER NOT NULL,  
    card_number     VARCHAR2(16) NOT NULL,  
    card_type       VARCHAR2(10) NOT NULL,  
    expiration_date DATE NOT NULL,  
    cvv_code        VARCHAR2(4)  NOT NULL,  
    issue_date      DATE NOT NULL,  
    card_status     VARCHAR2(10) DEFAULT 'ACTIVE' NOT NULL, 
    account_id      NUMBER NOT NULL,  
    customer_id     NUMBER NOT NULL,  
    CONSTRAINT pk_card PRIMARY KEY (card_id),  
    CONSTRAINT uq_card_number UNIQUE (card_number),  
    CONSTRAINT ck_card_dates  CHECK (expiration_date > issue_date),  
    CONSTRAINT fk_card_account  FOREIGN KEY (account_id)  REFERENCES account (account_id),  
    CONSTRAINT fk_card_customer FOREIGN KEY (customer_id) REFERENCES customer (customer_id)
);

CREATE SEQUENCE seq_card_id START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER trg_card_id
    BEFORE INSERT ON card
    FOR EACH ROW
    WHEN (NEW.card_id IS NULL)
    BEGIN
        SELECT seq_card_id.NEXTVAL INTO :NEW.card_id FROM dual;
END;
/

CREATE TABLE loan (  
    loan_id          NUMBER NOT NULL,
    loan_amount      NUMBER(15,2) NOT NULL,  
    interest_rate    NUMBER(5,2)  NOT NULL,
    term             NUMBER(3)    NOT NULL, 
    application_date DATE         NOT NULL,  
    approval_status  VARCHAR2(10) DEFAULT 'PENDING' NOT NULL,  
    customer_id      NUMBER       NOT NULL,  
    CONSTRAINT pk_loan PRIMARY KEY (loan_id),  
    CONSTRAINT ck_loan_amount CHECK (loan_amount > 0),  
    CONSTRAINT ck_loan_term   CHECK (term > 0),   
    CONSTRAINT fk_loan_customer FOREIGN KEY (customer_id) REFERENCES customer (customer_id)
);

CREATE SEQUENCE seq_loan_id START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER trg_loan_id
    BEFORE INSERT ON loan
    FOR EACH ROW
    WHEN (NEW.loan_id IS NULL)
    BEGIN
        SELECT seq_loan_id.NEXTVAL INTO :NEW.loan_id FROM dual;
END;
/
CREATE TABLE loan_payment ( 
    payment_id           NUMBER NOT NULL, 
    loan_id              NUMBER NOT NULL,  
    customer_id          NUMBER NOT NULL, 
    account_id           NUMBER NOT NULL, 
    payment_date         DATE   NOT NULL, 
    payment_amount       NUMBER(15,2) NOT NULL,  
    remaining_balance    NUMBER(15,2) NOT NULL,  
    payment_status       VARCHAR2(10) DEFAULT 'PAID' NOT NULL,  
    late_fee             NUMBER(15,2),  
    account_cut_off_date DATE,  
    CONSTRAINT pk_loan_payment PRIMARY KEY (payment_id),  
    CONSTRAINT ck_pay_amount  CHECK (payment_amount > 0), 
    CONSTRAINT ck_pay_remain  CHECK (remaining_balance >= 0), 
    CONSTRAINT fk_pay_loan     FOREIGN KEY (loan_id)     REFERENCES loan (loan_id),  
    CONSTRAINT fk_pay_customer FOREIGN KEY (customer_id) REFERENCES customer (customer_id),  
    CONSTRAINT fk_pay_account  FOREIGN KEY (account_id)  REFERENCES account (account_id)
);

CREATE SEQUENCE seq_payment_id START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER trg_payment_id
    BEFORE INSERT ON loan_payment
    FOR EACH ROW
    WHEN (NEW.payment_id IS NULL)
    BEGIN
        SELECT seq_payment_id.NEXTVAL INTO :NEW.payment_id FROM dual;
END;
/

CREATE TABLE transactions (
    transaction_id      NUMBER NOT NULL, 
    transaction_date    DATE DEFAULT SYSDATE NOT NULL,  
    transaction_type    VARCHAR2(12) NOT NULL, 
    amount              NUMBER(15,2) NOT NULL, 
    description         VARCHAR2(200),  
    sender_account_id   NUMBER NOT NULL, 
    receiver_account_id NUMBER, 
    ecustomer_id        NUMBER, 
    card_id             NUMBER, 
    employee_id         NUMBER,  
    CONSTRAINT pk_transactions PRIMARY KEY (transaction_id),  
    CONSTRAINT ck_tr_type   CHECK (transaction_type IN ('WITHDRAWAL','TRANSFER','DEPOSIT')),  
    CONSTRAINT ck_tr_amount CHECK (amount > 0),    
    CONSTRAINT fk_tr_sender   FOREIGN KEY (sender_account_id)   REFERENCES account (account_id), 
    CONSTRAINT fk_tr_receiver FOREIGN KEY (receiver_account_id) REFERENCES account (account_id),  
    CONSTRAINT fk_tr_ecust    FOREIGN KEY (ecustomer_id)        REFERENCES external_customer (ecustomer_id),  
    CONSTRAINT fk_tr_card     FOREIGN KEY (card_id)             REFERENCES card (card_id),
    CONSTRAINT fk_tr_employee FOREIGN KEY (employee_id)         REFERENCES employee (employee_id)
);

CREATE SEQUENCE seq_transaction_id START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER trg_transaction_id
    BEFORE INSERT ON transactions
    FOR EACH ROW
    WHEN (NEW.transaction_id IS NULL)
    BEGIN
        SELECT seq_transaction_id.NEXTVAL INTO :NEW.transaction_id FROM dual;
END;
/


