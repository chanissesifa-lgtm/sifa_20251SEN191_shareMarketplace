/*******************************************************************************
 * Author       : Sifa Sonia Chanisse
 * Student ID   : 20251SEN191
 * Group        : Group D
 * Project Name : Local Company Share Marketplace (GRP_20251SEN191_SIFA_MKT_DB)
 * Script       : 01_prc_record_share_trade.sql
 * Purpose      : Execute and log a BUY or SELL share trade with validation,
 *                wallet/offering updates, and SAVEPOINT/ROLLBACK safety.
 ******************************************************************************/
CREATE OR REPLACE PROCEDURE prc_record_share_trade (
    p_investor_id       IN     investors.investor_id%TYPE,
    p_offering_id       IN     share_offerings.offering_id%TYPE,
    p_trade_type        IN     VARCHAR2,
    p_share_qty         IN     transactions.shares_quantity%TYPE,
    p_new_wallet_bal    OUT    investors.wallet_balance%TYPE,
    p_transaction_id    IN OUT transactions.transaction_id%TYPE
)
IS
    v_kyc_status        investors.kyc_status%TYPE;
    v_wallet_balance    investors.wallet_balance%TYPE;
    v_investor_type     investors.investor_type%TYPE;
    v_available_shares  share_offerings.available_shares%TYPE;
    v_price_per_share   share_offerings.price_per_share%TYPE;
    v_offering_status   share_offerings.offering_status%TYPE;
    v_trade_type        VARCHAR2(10);
    v_gross_amount      NUMBER(15, 2);
    v_fee_amount        NUMBER(15, 2);
    v_net_amount        NUMBER(15, 2);
    v_tx_id             transactions.transaction_id%TYPE;

    ex_invalid_params   EXCEPTION;
    ex_kyc_failed       EXCEPTION;
    ex_insufficient_bal EXCEPTION;
    ex_insufficient_sh  EXCEPTION;
    ex_offering_closed  EXCEPTION;
BEGIN
    SAVEPOINT sp_trade_start;

    v_trade_type := UPPER(TRIM(p_trade_type));

    IF p_investor_id IS NULL OR p_investor_id <= 0
       OR p_offering_id IS NULL OR p_offering_id <= 0
       OR p_share_qty IS NULL OR p_share_qty <= 0
       OR v_trade_type NOT IN ('BUY', 'SELL') THEN
        RAISE ex_invalid_params;
    END IF;

    SELECT kyc_status, wallet_balance, investor_type
      INTO v_kyc_status, v_wallet_balance, v_investor_type
      FROM investors
     WHERE investor_id = p_investor_id
       FOR UPDATE;

    IF UPPER(TRIM(NVL(v_kyc_status, 'PENDING'))) <> 'VERIFIED' THEN
        RAISE ex_kyc_failed;
    END IF;

    SELECT available_shares, price_per_share, offering_status
      INTO v_available_shares, v_price_per_share, v_offering_status
      FROM share_offerings
     WHERE offering_id = p_offering_id
       FOR UPDATE;

    IF UPPER(TRIM(NVL(v_offering_status, 'CLOSED'))) NOT IN ('OPEN', 'ACTIVE') THEN
        RAISE ex_offering_closed;
    END IF;

    v_gross_amount := ROUND(p_share_qty * v_price_per_share, 2);
    v_fee_amount   := fnc_calc_trade_fee(v_gross_amount, v_investor_type);

    IF v_trade_type = 'BUY' THEN
        IF NVL(v_available_shares, 0) < p_share_qty THEN
            RAISE ex_insufficient_sh;
        END IF;

        v_net_amount := v_gross_amount + v_fee_amount;
        IF NVL(v_wallet_balance, 0) < v_net_amount THEN
            RAISE ex_insufficient_bal;
        END IF;

        v_wallet_balance   := NVL(v_wallet_balance, 0) - v_net_amount;
        v_available_shares := NVL(v_available_shares, 0) - p_share_qty;
    ELSE
        v_net_amount       := GREATEST(v_gross_amount - v_fee_amount, 0);
        v_wallet_balance   := NVL(v_wallet_balance, 0) + v_net_amount;
        v_available_shares := NVL(v_available_shares, 0) + p_share_qty;
    END IF;

    UPDATE investors
       SET wallet_balance = v_wallet_balance
     WHERE investor_id = p_investor_id;

    UPDATE share_offerings
       SET available_shares = v_available_shares
     WHERE offering_id = p_offering_id;

    SELECT NVL(MAX(transaction_id), 0) + 1
      INTO v_tx_id
      FROM transactions;

    INSERT INTO transactions (
        transaction_id,
        investor_id,
        offering_id,
        transaction_type,
        shares_quantity,
        execution_price,
        total_amount,
        tx_status,
        executed_at
    ) VALUES (
        v_tx_id,
        p_investor_id,
        p_offering_id,
        v_trade_type,
        p_share_qty,
        v_price_per_share,
        v_net_amount,
        'COMPLETED',
        SYSTIMESTAMP
    );

    p_new_wallet_bal := v_wallet_balance;
    p_transaction_id := v_tx_id;

    COMMIT;

EXCEPTION
    WHEN ex_invalid_params THEN
        ROLLBACK TO sp_trade_start;
        raise_application_error(-20101, 'Invalid trade parameters: check investor ID, offering ID, trade type (BUY/SELL), and share quantity.');
    WHEN ex_kyc_failed THEN
        ROLLBACK TO sp_trade_start;
        raise_application_error(-20102, 'Investor ' || p_investor_id || ' is not KYC VERIFIED.');
    WHEN ex_offering_closed THEN
        ROLLBACK TO sp_trade_start;
        raise_application_error(-20103, 'Share offering ' || p_offering_id || ' is not open for trading.');
    WHEN ex_insufficient_sh THEN
        ROLLBACK TO sp_trade_start;
        raise_application_error(-20104, 'Insufficient available shares in offering ' || p_offering_id || '.');
    WHEN ex_insufficient_bal THEN
        ROLLBACK TO sp_trade_start;
        raise_application_error(-20105, 'Insufficient wallet balance for investor ' || p_investor_id || '.');
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_trade_start;
        raise_application_error(-20106, 'Referenced investor or share offering does not exist.');
    WHEN OTHERS THEN
        ROLLBACK TO sp_trade_start;
        raise_application_error(-20199, 'Trade execution failed: ' || SQLERRM);
END prc_record_share_trade;
/
SHOW ERRORS PROCEDURE prc_record_share_trade;