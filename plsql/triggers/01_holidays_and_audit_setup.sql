
/*******************************************************************************
 * Author       : Sifa Sonia Chanisse
 * Student ID   : 20251SEN191
 * Group        : Group D
 * Project Name : Local Company Share Marketplace (GRP_20251SEN191_SIFA_MKT_DB)
 * Script       : 01_trg_investors_wallet_audit.sql
 * Purpose      : Guard against negative wallet balances and log balance changes.
 ******************************************************************************/
CREATE OR REPLACE TRIGGER trg_investors_wallet_audit
BEFORE UPDATE OF wallet_balance ON investors
FOR EACH ROW
BEGIN
    IF :NEW.wallet_balance < 0 THEN
        raise_application_error(-20201, 'Wallet balance cannot be negative for investor ' || :NEW.investor_id || '.');
    END IF;

    IF NVL(:OLD.wallet_balance, 0) <> NVL(:NEW.wallet_balance, 0) THEN
        INSERT INTO audit_log (
            table_name,
            operation_type,
            record_id,
            old_value,
            new_value
        ) VALUES (
            'INVESTORS',
            'UPDATE_WALLET',
            TO_CHAR(:NEW.investor_id),
            'WALLET_BALANCE=' || NVL(TO_CHAR(:OLD.wallet_balance), 'NULL'),
            'WALLET_BALANCE=' || NVL(TO_CHAR(:NEW.wallet_balance), 'NULL')
        );
    END IF;
END trg_investors_wallet_audit;
/
SHOW ERRORS TRIGGER trg_investors_wallet_audit;