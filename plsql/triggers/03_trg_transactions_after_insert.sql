-- Student: Sifa Sonia Chanisse | ID: 20251SEN191 | Group: Group D | Project: GRP_20251SEN191_SIFA_MKT_DB | File: plsql\triggers\03_trg_transactions_after_insert.sql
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

