
/*******************************************************************************
 * Author       : Sifa Sonia Chanisse
 * Student ID   : 20251SEN191
 * Group        : Group D
 * Project Name : Local Company Share Marketplace (GRP_20251SEN191_SIFA_MKT_DB)
 * Script       : 02_fnc_is_investor_eligible.sql
 * Purpose      : Validate whether an investor is KYC-verified and has enough
 *                wallet balance for a requested trade amount.
 ******************************************************************************/
CREATE OR REPLACE FUNCTION fnc_is_investor_eligible (
    p_investor_id     IN investors.investor_id%TYPE,
    p_required_amount IN NUMBER
) RETURN VARCHAR2
IS
    v_kyc_status      investors.kyc_status%TYPE;
    v_wallet_balance  investors.wallet_balance%TYPE;
    ex_bad_amount     EXCEPTION;
BEGIN
    IF p_investor_id IS NULL OR p_investor_id <= 0 THEN
        raise_application_error(-20001, 'Investor ID must be a positive number.');
    END IF;

    IF p_required_amount IS NULL OR p_required_amount < 0 THEN
        RAISE ex_bad_amount;
    END IF;

    SELECT kyc_status, wallet_balance
      INTO v_kyc_status, v_wallet_balance
      FROM investors
     WHERE investor_id = p_investor_id;

    IF UPPER(TRIM(v_kyc_status)) = 'VERIFIED' AND NVL(v_wallet_balance, 0) >= p_required_amount THEN
        RETURN 'Y';
    ELSE
        RETURN 'N';
    END IF;

EXCEPTION
    WHEN ex_bad_amount THEN
        raise_application_error(-20003, 'Required amount cannot be null or negative.');
    WHEN NO_DATA_FOUND THEN
        raise_application_error(-20002, 'Investor ID ' || p_investor_id || ' was not found.');
    WHEN OTHERS THEN
        raise_application_error(-20099, 'Error checking investor eligibility: ' || SQLERRM);
END fnc_is_investor_eligible;
/
SHOW ERRORS FUNCTION fnc_is_investor_eligible;