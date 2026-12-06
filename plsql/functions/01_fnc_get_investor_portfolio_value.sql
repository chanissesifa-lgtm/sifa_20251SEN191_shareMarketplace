/*******************************************************************************
 * Author       : Sifa Sonia Chanisse
 * Student ID   : 20251SEN191
 * Group        : Group D
 * Project Name : Local Company Share Marketplace (GRP_20251SEN191_SIFA_MKT_DB)
 * Script       : 01_fnc_get_investor_portfolio_value.sql
 * Purpose      : Calculate an investor's total portfolio value (wallet balance
 *                plus net value of shares traded).
 ******************************************************************************/
CREATE OR REPLACE FUNCTION fnc_get_investor_portfolio_value (
    p_investor_id IN investors.investor_id%TYPE
) RETURN NUMBER
IS
    v_wallet_balance   investors.wallet_balance%TYPE;
    v_holdings_value   NUMBER(15, 2) := 0;
    ex_invalid_input   EXCEPTION;
BEGIN
    IF p_investor_id IS NULL OR p_investor_id <= 0 THEN
        RAISE ex_invalid_input;
    END IF;

    SELECT wallet_balance
      INTO v_wallet_balance
      FROM investors
     WHERE investor_id = p_investor_id;

    SELECT NVL(SUM(
               CASE UPPER(t.transaction_type)
                   WHEN 'BUY'  THEN t.shares_quantity * t.execution_price
                   WHEN 'SELL' THEN -(t.shares_quantity * t.execution_price)
                   ELSE 0
               END
           ), 0)
      INTO v_holdings_value
      FROM transactions t
     WHERE t.investor_id = p_investor_id;

    RETURN NVL(v_wallet_balance, 0) + GREATEST(v_holdings_value, 0);

EXCEPTION
    WHEN ex_invalid_input THEN
        raise_application_error(-20001, 'Investor ID must be a positive number.');
    WHEN NO_DATA_FOUND THEN
        raise_application_error(-20002, 'Investor ID ' || p_investor_id || ' was not found.');
    WHEN OTHERS THEN
        raise_application_error(-20099, 'Error calculating portfolio value: ' || SQLERRM);
END fnc_get_investor_portfolio_value;
/
SHOW ERRORS FUNCTION fnc_get_investor_portfolio_value;