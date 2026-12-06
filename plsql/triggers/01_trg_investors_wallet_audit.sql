-- Student: Sifa Sonia Chanisse | ID: 20251SEN191 | Group: Group D | Project: GRP_20251SEN191_SIFA_MKT_DB | File: plsql\triggers\01_trg_investors_wallet_audit.sql
CREATE OR REPLACE TRIGGER trg_investors_wallet_audit
BEFORE UPDATE OF wallet_balance ON investors
FOR EACH ROW
BEGIN
    IF :NEW.wallet_balance < 0 THEN
        raise_application_error(-20201, 'Wallet balance cannot be negative for investor ' || :NEW.investor_id || '.');
    END IF;

    IF NVL(:OLD.wallet_balance, 0) <> NVL(:NEW.wallet_balance, 0) THEN
        INSERT INTO audit_log (
            investor_id,
            table_name,
            action_type,
            record_key,
            action_details
        ) VALUES (
            :NEW.investor_id,
            'INVESTORS',
            'UPDATE',
            TO_CHAR(:NEW.investor_id),
            'WALLET_TOPUP_OR_ADJ OLD_BAL=' || NVL(TO_CHAR(:OLD.wallet_balance), 'NULL') ||
            ',NEW_BAL=' || NVL(TO_CHAR(:NEW.wallet_balance), 'NULL')
        );
    END IF;
END trg_investors_wallet_audit;
/
SHOW ERRORS TRIGGER trg_investors_wallet_audit;

