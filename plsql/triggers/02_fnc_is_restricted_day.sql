
/*******************************************************************************
 * Author       : Sifa Sonia Chanisse
 * Student ID   : 20251SEN191
 * Group        : Group D
 * Project Name : Local Company Share Marketplace (GRP_20251SEN191_SIFA_MKT_DB)
 * Script       : 02_trg_offerings_guard_audit.sql
 * Purpose      : Validate share counts/prices on SHARE_OFFERINGS and log updates.
 ******************************************************************************/
CREATE OR REPLACE TRIGGER trg_offerings_guard_audit
BEFORE INSERT OR UPDATE ON share_offerings
FOR EACH ROW
BEGIN
    IF :NEW.total_shares <= 0 OR :NEW.price_per_share <= 0 THEN
        raise_application_error(-20202, 'Total shares and price per share must be greater than zero.');
    END IF;

    IF :NEW.available_shares < 0 OR :NEW.available_shares > :NEW.total_shares THEN
        raise_application_error(-20203, 'Available shares must be between 0 and total shares (' || :NEW.total_shares || ').');
    END IF;

    IF UPDATING THEN
        INSERT INTO audit_log (
            table_name,
            operation_type,
            record_id,
            old_value,
            new_value
        ) VALUES (
            'SHARE_OFFERINGS',
            'UPDATE',
            TO_CHAR(:NEW.offering_id),
            'AVAIL=' || :OLD.available_shares || ',PRICE=' || :OLD.price_per_share || ',STATUS=' || :OLD.offering_status,
            'AVAIL=' || :NEW.available_shares || ',PRICE=' || :NEW.price_per_share || ',STATUS=' || :NEW.offering_status
        );
    END IF;
END trg_offerings_guard_audit;
/
SHOW ERRORS TRIGGER trg_offerings_guard_audit;