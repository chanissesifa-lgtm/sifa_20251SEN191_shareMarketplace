/*******************************************************************************
 * Author       : Sifa Sonia Chanisse
 * Student ID   : 20251SEN191
 * Group        : Group D
 * Project Name : Local Company Share Marketplace (GRP_20251SEN191_SIFA_MKT_DB)
 * Script       : 01_test_marketplace_phase5_6.sql
 * Purpose      : Verify object validity and exercise Phase V & VI objects.
 ******************************************************************************/
SET SERVEROUTPUT ON SIZE UNLIMITED

PROMPT === 1. Check All SIFA_ADMIN Objects ===
SELECT object_name, object_type, status
  FROM all_objects
 WHERE owner = 'SIFA_ADMIN'
   AND object_type IN ('FUNCTION', 'PROCEDURE', 'PACKAGE', 'PACKAGE BODY', 'TRIGGER')
 ORDER BY object_type, object_name;

PROMPT === 2. Check Any Invalid Objects ===
SELECT object_name, object_type, status
  FROM all_objects
 WHERE owner = 'SIFA_ADMIN'
   AND status <> 'VALID';

PROMPT === 3. Test Scalar Functions ===
DECLARE
    v_fee       NUMBER;
    v_elig      VARCHAR2(10);
    v_port_val  NUMBER;
    v_eps       NUMBER;
    v_inv_id    investors.investor_id%TYPE;
    v_co_id     companies.company_id%TYPE;
BEGIN
    v_fee := fnc_calc_trade_fee(1000, 'INDIVIDUAL');
    DBMS_OUTPUT.PUT_LINE('Fee (1000, INDIVIDUAL): ' || v_fee);

    v_fee := fnc_calc_trade_fee(1000, 'INSTITUTIONAL');
    DBMS_OUTPUT.PUT_LINE('Fee (1000, INSTITUTIONAL): ' || v_fee);

    BEGIN
        SELECT MIN(investor_id) INTO v_inv_id FROM investors;
        IF v_inv_id IS NOT NULL THEN
            v_elig := fnc_is_investor_eligible(v_inv_id, 100);
            v_port_val := fnc_get_investor_portfolio_value(v_inv_id);
            DBMS_OUTPUT.PUT_LINE('Investor ' || v_inv_id || ' Eligible (100): ' || v_elig || ', Portfolio: ' || v_port_val);
        ELSE
            DBMS_OUTPUT.PUT_LINE('No rows in INVESTORS table yet.');
        END IF;
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Investor test note: ' || SQLERRM);
    END;

    BEGIN
        SELECT MIN(company_id) INTO v_co_id FROM companies;
        IF v_co_id IS NOT NULL THEN
            v_eps := fnc_get_latest_eps(v_co_id);
            DBMS_OUTPUT.PUT_LINE('Company ' || v_co_id || ' Latest EPS: ' || v_eps);
        ELSE
            DBMS_OUTPUT.PUT_LINE('No rows in COMPANIES table yet.');
        END IF;
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('EPS test note: ' || SQLERRM);
    END;
END;
/

PROMPT === 4. Test Wallet Top-Up & Reprice (Rolled Back After Test) ===
DECLARE
    v_inv_id   investors.investor_id%TYPE;
    v_bal      investors.wallet_balance%TYPE;
    v_cnt      PLS_INTEGER := 0;
BEGIN
    SELECT MIN(investor_id) INTO v_inv_id FROM investors;
    IF v_inv_id IS NOT NULL THEN
        prc_top_up_investor_wallet(v_inv_id, 50, v_bal);
        DBMS_OUTPUT.PUT_LINE('Top-up test new balance: ' || v_bal);
    END IF;

    prc_batch_reprice_offerings('TECHNOLOGY', 5, v_cnt);
    DBMS_OUTPUT.PUT_LINE('Batch reprice test rows touched: ' || v_cnt);

    ROLLBACK;
END;
/

PROMPT === 5. Recent Audit Log Rows ===
SELECT audit_id, table_name, operation_type, record_id, new_value, changed_at
  FROM audit_log
 ORDER BY audit_id DESC
 FETCH FIRST 10 ROWS ONLY;