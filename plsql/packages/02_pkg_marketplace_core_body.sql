
/*******************************************************************************
 * Author       : Sifa Sonia Chanisse
 * Student ID   : 20251SEN191
 * Group        : Group D
 * Project Name : Local Company Share Marketplace (GRP_20251SEN191_SIFA_MKT_DB)
 * Script       : 02_pkg_marketplace_core_body.sql
 * Purpose      : Package body for PKG_MARKETPLACE_CORE with private helper
 *                validation logic.
 ******************************************************************************/
CREATE OR REPLACE PACKAGE BODY pkg_marketplace_core
IS
    PROCEDURE prv_assert_positive (
        p_value IN NUMBER,
        p_label IN VARCHAR2
    )
    IS
    BEGIN
        IF p_value IS NULL OR p_value <= 0 THEN
            raise_application_error(-20001, p_label || ' must be greater than zero.');
        END IF;
    END prv_assert_positive;

    FUNCTION fnc_get_investor_portfolio_value (
        p_investor_id IN investors.investor_id%TYPE
    ) RETURN NUMBER
    IS
        v_wallet_balance investors.wallet_balance%TYPE;
        v_holdings_value NUMBER(15, 2) := 0;
    BEGIN
        prv_assert_positive(p_investor_id, 'Investor ID');

        SELECT wallet_balance
          INTO v_wallet_balance
          FROM investors
         WHERE investor_id = p_investor_id;

        SELECT NVL(SUM(
                   CASE UPPER(t.transaction_type)
                       WHEN gc_tx_buy  THEN t.shares_quantity * t.execution_price
                       WHEN gc_tx_sell THEN -(t.shares_quantity * t.execution_price)
                       ELSE 0
                   END
               ), 0)
          INTO v_holdings_value
          FROM transactions t
         WHERE t.investor_id = p_investor_id;

        RETURN NVL(v_wallet_balance, 0) + GREATEST(v_holdings_value, 0);
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            raise_application_error(-20002, 'Investor ID ' || p_investor_id || ' was not found.');
        WHEN OTHERS THEN
            raise_application_error(-20099, 'Error calculating portfolio value: ' || SQLERRM);
    END fnc_get_investor_portfolio_value;

    FUNCTION fnc_is_investor_eligible (
        p_investor_id     IN investors.investor_id%TYPE,
        p_required_amount IN NUMBER
    ) RETURN VARCHAR2
    IS
        v_kyc_status     investors.kyc_status%TYPE;
        v_wallet_balance investors.wallet_balance%TYPE;
    BEGIN
        prv_assert_positive(p_investor_id, 'Investor ID');

        IF p_required_amount IS NULL OR p_required_amount < 0 THEN
            raise_application_error(-20003, 'Required amount cannot be null or negative.');
        END IF;

        SELECT kyc_status, wallet_balance
          INTO v_kyc_status, v_wallet_balance
          FROM investors
         WHERE investor_id = p_investor_id;

        IF UPPER(TRIM(v_kyc_status)) = gc_kyc_verified
           AND NVL(v_wallet_balance, 0) >= p_required_amount THEN
            RETURN 'Y';
        ELSE
            RETURN 'N';
        END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            raise_application_error(-20002, 'Investor ID ' || p_investor_id || ' was not found.');
        WHEN OTHERS THEN
            raise_application_error(-20099, 'Error checking investor eligibility: ' || SQLERRM);
    END fnc_is_investor_eligible;

    FUNCTION fnc_get_latest_eps (
        p_company_id IN companies.company_id%TYPE
    ) RETURN NUMBER
    IS
        v_latest_eps company_performance.earnings_per_share%TYPE;
    BEGIN
        prv_assert_positive(p_company_id, 'Company ID');

        SELECT earnings_per_share
          INTO v_latest_eps
          FROM (
              SELECT cp.earnings_per_share
                FROM company_performance cp
               WHERE cp.company_id = p_company_id
               ORDER BY cp.fiscal_year DESC, cp.performance_id DESC
          )
         WHERE ROWNUM = 1;

        RETURN NVL(v_latest_eps, 0);
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            raise_application_error(-20005, 'No performance record found for company ID ' || p_company_id || '.');
        WHEN OTHERS THEN
            raise_application_error(-20099, 'Error retrieving latest EPS: ' || SQLERRM);
    END fnc_get_latest_eps;

    FUNCTION fnc_calc_trade_fee (
        p_gross_amount  IN NUMBER,
        p_investor_type IN VARCHAR2
    ) RETURN NUMBER
    IS
        c_retail_rate  CONSTANT NUMBER := 0.015;
        c_inst_rate    CONSTANT NUMBER := 0.008;
        c_default_rate CONSTANT NUMBER := 0.012;
        v_rate         NUMBER;
    BEGIN
        prv_assert_positive(p_gross_amount, 'Gross trade amount');

        CASE UPPER(TRIM(NVL(p_investor_type, 'INDIVIDUAL')))
            WHEN 'INSTITUTIONAL' THEN v_rate := c_inst_rate;
            WHEN 'INDIVIDUAL'    THEN v_rate := c_retail_rate;
            ELSE                      v_rate := c_default_rate;
        END CASE;

        RETURN ROUND(p_gross_amount * v_rate, 2);
    EXCEPTION
        WHEN OTHERS THEN
            raise_application_error(-20099, 'Error calculating trade fee: ' || SQLERRM);
    END fnc_calc_trade_fee;

    PROCEDURE prc_record_share_trade (
        p_investor_id       IN     investors.investor_id%TYPE,
        p_offering_id       IN     share_offerings.offering_id%TYPE,
        p_trade_type        IN     VARCHAR2,
        p_share_qty         IN     transactions.shares_quantity%TYPE,
        p_new_wallet_bal    OUT    investors.wallet_balance%TYPE,
        p_transaction_id    IN OUT transactions.transaction_id%TYPE
    )
    IS
    BEGIN
        prc_record_share_trade(
            p_investor_id    => p_investor_id,
            p_offering_id    => p_offering_id,
            p_trade_type     => p_trade_type,
            p_share_qty      => p_share_qty,
            p_new_wallet_bal => p_new_wallet_bal,
            p_transaction_id => p_transaction_id
        );
    END prc_record_share_trade;

    PROCEDURE prc_open_share_offering (
        p_company_id     IN  share_offerings.company_id%TYPE,
        p_total_shares   IN  share_offerings.total_shares%TYPE,
        p_price_per_sh   IN  share_offerings.price_per_share%TYPE,
        p_offering_id    OUT share_offerings.offering_id%TYPE
    )
    IS
    BEGIN
        prc_open_share_offering(
            p_company_id   => p_company_id,
            p_total_shares => p_total_shares,
            p_price_per_sh => p_price_per_sh,
            p_offering_id  => p_offering_id
        );
    END prc_open_share_offering;

    PROCEDURE prc_top_up_investor_wallet (
        p_investor_id    IN     investors.investor_id%TYPE,
        p_deposit_amount IN     NUMBER,
        p_wallet_balance IN OUT investors.wallet_balance%TYPE
    )
    IS
    BEGIN
        prc_top_up_investor_wallet(
            p_investor_id    => p_investor_id,
            p_deposit_amount => p_deposit_amount,
            p_wallet_balance => p_wallet_balance
        );
    END prc_top_up_investor_wallet;

    PROCEDURE prc_batch_reprice_offerings (
        p_sector        IN     companies.sector%TYPE,
        p_pct_change    IN     NUMBER,
        p_updated_count IN OUT PLS_INTEGER
    )
    IS
    BEGIN
        prc_batch_reprice_offerings(
            p_sector        => p_sector,
            p_pct_change    => p_pct_change,
            p_updated_count => p_updated_count
        );
    END prc_batch_reprice_offerings;
END pkg_marketplace_core;
/
SHOW ERRORS PACKAGE BODY pkg_marketplace_core;