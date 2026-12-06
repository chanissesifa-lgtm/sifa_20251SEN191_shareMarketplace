
/*******************************************************************************
 * Author       : Sifa Sonia Chanisse
 * Student ID   : 20251SEN191
 * Group        : Group D
 * Project Name : Local Company Share Marketplace (GRP_20251SEN191_SIFA_MKT_DB)
 * Script       : 04_fnc_calc_trade_fee.sql
 * Purpose      : Calculate transaction fee based on trade amount and investor
 *                type (INDIVIDUAL vs. INSTITUTIONAL).
 ******************************************************************************/
CREATE OR REPLACE FUNCTION fnc_calc_trade_fee (
    p_gross_amount  IN NUMBER,
    p_investor_type IN VARCHAR2
) RETURN NUMBER
IS
    c_retail_rate   CONSTANT NUMBER := 0.015; -- 1.5%
    c_inst_rate     CONSTANT NUMBER := 0.008; -- 0.8%
    c_default_rate  CONSTANT NUMBER := 0.012; -- 1.2%
    v_rate          NUMBER;
    ex_bad_trade    EXCEPTION;
BEGIN
    IF p_gross_amount IS NULL OR p_gross_amount <= 0 THEN
        RAISE ex_bad_trade;
    END IF;

    CASE UPPER(TRIM(NVL(p_investor_type, 'INDIVIDUAL')))
        WHEN 'INSTITUTIONAL' THEN v_rate := c_inst_rate;
        WHEN 'INDIVIDUAL'    THEN v_rate := c_retail_rate;
        ELSE                      v_rate := c_default_rate;
    END CASE;

    RETURN ROUND(p_gross_amount * v_rate, 2);

EXCEPTION
    WHEN ex_bad_trade THEN
        raise_application_error(-20006, 'Gross trade amount must be greater than zero.');
    WHEN OTHERS THEN
        raise_application_error(-20099, 'Error calculating trade fee: ' || SQLERRM);
END fnc_calc_trade_fee;
/
SHOW ERRORS FUNCTION fnc_calc_trade_fee;