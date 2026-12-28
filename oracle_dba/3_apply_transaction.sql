CREATE OR REPLACE TRIGGER trg_apply_transaction
    BEFORE INSERT ON transactions
    FOR EACH ROW
BEGIN
    IF :NEW.transaction_type = 'DEPOSIT' THEN
        UPDATE account
        SET balance = balance + :NEW.amount
        WHERE account_id = :NEW.sender_account_id;
    ELSE
        UPDATE account
        SET balance = balance - :NEW.amount
        WHERE account_id = :NEW.sender_account_id
          AND balance >= :NEW.amount;

        IF SQL%ROWCOUNT = 0 THEN
            RAISE_APPLICATION_ERROR(-20004, 'Insufficient balance.');
        END IF;

        IF :NEW.transaction_type = 'TRANSFER'
           AND :NEW.receiver_account_id IS NOT NULL THEN
            UPDATE account
            SET balance = balance + :NEW.amount
            WHERE account_id = :NEW.receiver_account_id;
        END IF;
    END IF;
END;
/
