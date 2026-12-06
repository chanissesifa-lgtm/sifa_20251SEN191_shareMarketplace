/*******************************************************************************
 * Author       : Sifa Sonia Chanisse
 * Student ID   : 20251SEN191
 * Group        : Group D
 * Project Name : Local Company Share Marketplace (GRP_20251SEN191_SIFA_MKT_DB)
 * Script       : 03_trg_transactions_after_insert.sql
 * Purpose      : Record an audit entry whenever a share transaction is inserted.
 ******************************************************************************/
CREATE OR REPLACE TRIGGER trg_transactions_after_insert
AFTER INSERT ON transactions
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (
        table_name,
        operation_type,
        record_id,
        old_value,
        new_value
    ) VALUES (
        'TRANSACTIONS',
        :NEW.transaction_type,
        TO_CHAR(:NEW.transaction_id),
        NULL,
        'INV=' || :NEW.investor_id ||
        ',OFF=' || :NEW.offering_id ||
        ',QTY=' || :NEW.shares_quantity ||
        ',PRC=' || :NEW.execution_price ||
        ',TOT=' || :NEW.total_amount ||
        ',ST='  || :NEW.tx_status
    );
END trg_transactions_after_insert;
/
SHOW ERRORS TRIGGER trg_transactions_after_insert;