CREATE OR REPLACE TRIGGER trg_transactions_after_insert
AFTER INSERT ON transactions
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (
        investor_id,
        table_name,
        action_type,
        record_key,
        action_details
    ) VALUES (
        :NEW.investor_id,
        'TRANSACTIONS',
        'INSERT',
        TO_CHAR(:NEW.transaction_id),
        'TX_TYPE=' || :NEW.transaction_type ||
        ',OFF=' || :NEW.offering_id ||
        ',QTY=' || :NEW.shares_quantity ||
        ',PRC=' || :NEW.execution_price ||
        ',TOT=' || :NEW.total_amount ||
        ',ST='  || :NEW.tx_status
    );
END trg_transactions_after_insert;
/
SHOW ERRORS TRIGGER trg_transactions_after_insert;
