CREATE OR REPLACE TRIGGER trg_apply_loan_payment
    BEFORE INSERT ON loan_payment
    FOR EACH ROW
DECLARE
    v_amount NUMBER;
    v_paid   NUMBER;
BEGIN
    SELECT loan_amount INTO v_amount
    FROM loan
    WHERE loan_id = :NEW.loan_id
    FOR UPDATE;

    SELECT NVL(SUM(payment_amount), 0) INTO v_paid
    FROM loan_payment
    WHERE loan_id = :NEW.loan_id;

    :NEW.remaining_balance := v_amount - v_paid - :NEW.payment_amount;

    IF :NEW.remaining_balance < 0 THEN
        RAISE_APPLICATION_ERROR(-20005, 'Payment exceeds remaining loan.');
    END IF;

    UPDATE account
    SET balance = balance - :NEW.payment_amount
    WHERE account_id = :NEW.account_id
      AND balance >= :NEW.payment_amount;

    IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(-20006, 'Insufficient balance.');
    END IF;
END;
/
