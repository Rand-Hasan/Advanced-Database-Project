CREATE OR REPLACE TRIGGER trg_protect_account
    BEFORE DELETE ON account
    FOR EACH ROW
DECLARE
    v_loans NUMBER;
BEGIN
    IF :OLD.balance > 0 THEN
        RAISE_APPLICATION_ERROR(-20002,
            'Cannot delete: account has a positive balance.');
    END IF;

    SELECT COUNT(*) INTO v_loans
    FROM loan l
    JOIN customer_account ca ON ca.customer_id = l.customer_id
    WHERE ca.account_id = :OLD.account_id
      AND l.approval_status = 'APPROVED'
      AND NOT EXISTS (SELECT 1 FROM loan_payment p
                      WHERE p.loan_id = l.loan_id
                        AND p.remaining_balance = 0);

    IF v_loans > 0 THEN
        RAISE_APPLICATION_ERROR(-20003,
            'Cannot delete: account owner has unpaid loans.');
    END IF;
END;
/
