
/*******************************************************************************
 * Author       : Sifa Sonia Chanisse
 * Student ID   : 20251SEN191
 * Group        : Group D
 * Project Name : Local Company Share Marketplace (GRP_20251SEN191_SIFA_MKT_DB)
 * Script       : 03_prc_top_up_investor_wallet.sql
 * Purpose      : Credit a deposit amount to an investor's wallet and return
 *                the updated balance via IN OUT parameter.
 ******************************************************************************/
CREATE OR REPLACE PROCEDURE prc_top_up_investor_wallet (
    p_investor_id    IN     investors.investor_id%TYPE,
    p_deposit_amount IN     NUMBER,
    p_wallet_balance IN OUT investors.wallet_balance%TYPE
)
IS
    v_current_bal    investors.wallet_balance%TYPE;
    ex_bad_deposit   EXCEPTION;
BEGIN
    SAVEPOINT sp_wallet_topup;

    IF p_investor_id IS NULL OR p_investor_id <= 0 THEN
        raise_application_error(-20120, 'Investor ID must be a positive number.');
    END IF;

    IF p_deposit_amount IS NULL OR p_deposit_amount <= 0 THEN
        RAISE ex_bad_deposit;
    END IF;

    SELECT wallet_balance
      INTO v_current_bal
      FROM investors
     WHERE investor_id = p_investor_id
       FOR UPDATE;

    v_current_bal := NVL(v_current_bal, 0) + ROUND(p_deposit_amount, 2);

    UPDATE investors
       SET wallet_balance = v_current_bal
     WHERE investor_id = p_investor_id;

    p_wallet_balance := v_current_bal;
    COMMIT;

EXCEPTION
    WHEN ex_bad_deposit THEN
        ROLLBACK TO sp_wallet_topup;
        raise_application_error(-20121, 'Deposit amount must be greater than zero.');
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_wallet_topup;
        raise_application_error(-20122, 'Investor ID ' || p_investor_id || ' was not found.');
    WHEN OTHERS THEN
        ROLLBACK TO sp_wallet_topup;
        raise_application_error(-20199, 'Wallet top-up failed: ' || SQLERRM);
END prc_top_up_investor_wallet;
/
SHOW ERRORS PROCEDURE prc_top_up_investor_wallet;