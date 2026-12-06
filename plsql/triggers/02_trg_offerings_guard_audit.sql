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
            investor_id,
            table_name,
            action_type,
            record_key,
            action_details
        ) VALUES (
            NULL,
            'SHARE_OFFERINGS',
            'UPDATE',
            TO_CHAR(:NEW.offering_id),
            'OLD[AVAIL=' || :OLD.available_shares || ',PRICE=' || :OLD.price_per_share || ',STATUS=' || :OLD.offering_status ||
            '] -> NEW[AVAIL=' || :NEW.available_shares || ',PRICE=' || :NEW.price_per_share || ',STATUS=' || :NEW.offering_status || ']'
        );
    END IF;
END trg_offerings_guard_audit;
/
SHOW ERRORS TRIGGER trg_offerings_guard_audit;
