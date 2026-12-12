-- ============================================================================
-- File: 04_compound_trigger.sql
-- Schema: SIFA_ADMIN (GRP_20251SEN191_SIFA_MKT_DB)
-- Purpose: Compound trigger on TRANSACTIONS to track trade settlement batches
--          and record audit entries cleanly without mutating-table conflicts.
-- ============================================================================

CREATE OR REPLACE TRIGGER trg_transactions_audit_compound
FOR INSERT ON transactions
COMPOUND TRIGGER

    TYPE t_trade_rec IS RECORD (
        trade_id         transactions.trade_id%TYPE,
        order_id         transactions.order_id%TYPE,
        executed_quantity transactions.executed_quantity%TYPE,
        executed_price   transactions.executed_price%TYPE,
        total_amount     transactions.total_amount%TYPE
    );
    TYPE t_trade_tab IS TABLE OF t_trade_rec INDEX BY PLS_INTEGER;

    g_trades     t_trade_tab;
    g_batch_user VARCHAR2(128);
    g_batch_time TIMESTAMP;

    BEFORE STATEMENT IS
    BEGIN
        g_trades.DELETE;
        g_batch_user := SYS_CONTEXT('USERENV', 'SESSION_USER');
        g_batch_time := SYSTIMESTAMP;
    END BEFORE STATEMENT;

    AFTER EACH ROW IS
        v_idx PLS_INTEGER := g_trades.COUNT + 1;
    BEGIN
        g_trades(v_idx).trade_id          := :NEW.trade_id;
        g_trades(v_idx).order_id          := :NEW.order_id;
        g_trades(v_idx).executed_quantity := :NEW.executed_quantity;
        g_trades(v_idx).executed_price    := :NEW.executed_price;
        g_trades(v_idx).total_amount      := :NEW.total_amount;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
        v_investor_id orders.investor_id%TYPE;
    BEGIN
        FOR i IN 1 .. g_trades.COUNT LOOP
            BEGIN
                SELECT o.investor_id
                  INTO v_investor_id
                  FROM orders o
                 WHERE o.order_id = g_trades(i).order_id;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    v_investor_id := NULL;
            END;

            INSERT INTO audit_logs (
                investor_id,
                action_name,
                target_object,
                details,
                logged_at
            ) VALUES (
                v_investor_id,
                'TRADE_EXECUTED',
                'TRANSACTIONS',
                'trade_id=' || g_trades(i).trade_id ||
                '; order_id=' || g_trades(i).order_id ||
                '; qty=' || g_trades(i).executed_quantity ||
                '; total=' || g_trades(i).total_amount ||
                '; user=' || g_batch_user,
                CAST(g_batch_time AS DATE)
            );
        END LOOP;
    END AFTER STATEMENT;

END trg_transactions_audit_compound;
/
SHOW ERRORS TRIGGER trg_transactions_audit_compound;
