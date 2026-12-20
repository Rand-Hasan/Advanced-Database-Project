//انشاء جدول للاختبار 
CREATE TABLE test_account (
    account_id NUMBER PRIMARY KEY,
    balance NUMBER
);

INSERT INTO test_account
VALUES (1001, 5000);

COMMIT;