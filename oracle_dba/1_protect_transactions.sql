CREATE OR REPLACE TRIGGER trg_protect_transactions
    BEFORE UPDATE OR DELETE ON transactions
BEGIN
    RAISE_APPLICATION_ERROR(-20001,
        'Transactions cannot be updated or deleted.');
END;
/
