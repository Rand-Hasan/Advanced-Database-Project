CREATE TABLE audit_log (
    log_id      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    table_name  VARCHAR2(30)  NOT NULL,
    record_id   NUMBER        NOT NULL,
    operation   VARCHAR2(10)  NOT NULL,
    old_values  CLOB CHECK (old_values IS JSON),
    new_values  CLOB CHECK (new_values IS JSON),
    changed_by  VARCHAR2(128) NOT NULL,
    changed_at  TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL
);

CREATE OR REPLACE TRIGGER trg_audit_account
    AFTER INSERT OR UPDATE OR DELETE ON account
    FOR EACH ROW
DECLARE
    v_op  VARCHAR2(10);
    v_old CLOB;
    v_new CLOB;
BEGIN
    IF INSERTING THEN
        v_op := 'INSERT';
    ELSIF UPDATING THEN
        v_op := 'UPDATE';
    ELSE
        v_op := 'DELETE';
    END IF;

    IF UPDATING OR DELETING THEN
        v_old := JSON_OBJECT(
            'account_id'     VALUE :OLD.account_id,
            'account_number' VALUE :OLD.account_number,
            'account_type'   VALUE :OLD.account_type,
            'balance'        VALUE :OLD.balance,
            'opening_date'   VALUE :OLD.opening_date,
            'branch_id'      VALUE :OLD.branch_id);
    END IF;

    IF INSERTING OR UPDATING THEN
        v_new := JSON_OBJECT(
            'account_id'     VALUE :NEW.account_id,
            'account_number' VALUE :NEW.account_number,
            'account_type'   VALUE :NEW.account_type,
            'balance'        VALUE :NEW.balance,
            'opening_date'   VALUE :NEW.opening_date,
            'branch_id'      VALUE :NEW.branch_id);
    END IF;

    INSERT INTO audit_log (table_name, record_id, operation,
                           old_values, new_values, changed_by)
    VALUES ('ACCOUNT', NVL(:NEW.account_id, :OLD.account_id), v_op,
            v_old, v_new, SYS_CONTEXT('USERENV', 'SESSION_USER'));
END;
/
