
/*******************************************************************************
 * Author       : Sifa Sonia Chanisse
 * Student ID   : 20251SEN191
 * Group        : Group D
 * Project Name : Local Company Share Marketplace (GRP_20251SEN191_SIFA_MKT_DB)
 * Script       : 01_pkg_marketplace_core_spec.sql
 * Purpose      : Public specification for core share marketplace constants,
 *                functions, and procedures.
 ******************************************************************************/
CREATE OR REPLACE PACKAGE pkg_marketplace_core
IS
    gc_kyc_verified     CONSTANT investors.kyc_status%TYPE          := 'VERIFIED';
    gc_status_open      CONSTANT share_offerings.offering_status%TYPE := 'OPEN';
    gc_tx_buy           CONSTANT transactions.transaction_type%TYPE   := 'BUY';
    gc_tx_sell          CONSTANT transactions.transaction_type%TYPE   := 'SELL';
    gc_tx_completed     CONSTANT transactions.tx_status%TYPE          := 'COMPLETED';

    FUNCTION fnc_get_investor_portfolio_value (
        p_investor_id IN investors.investor_id%TYPE
    ) RETURN NUMBER;

    FUNCTION fnc_is_investor_eligible (
        p_investor_id     IN investors.investor_id%TYPE,
        p_required_amount IN NUMBER
    ) RETURN VARCHAR2;

    FUNCTION fnc_get_latest_eps (
        p_company_id IN companies.company_id%TYPE
    ) RETURN NUMBER;

    FUNCTION fnc_calc_trade_fee (
        p_gross_amount  IN NUMBER,
        p_investor_type IN VARCHAR2
    ) RETURN NUMBER;

    PROCEDURE prc_record_share_trade (
        p_investor_id       IN     investors.investor_id%TYPE,
        p_offering_id       IN     share_offerings.offering_id%TYPE,
        p_trade_type        IN     VARCHAR2,
        p_share_qty         IN     transactions.shares_quantity%TYPE,
        p_new_wallet_bal    OUT    investors.wallet_balance%TYPE,
        p_transaction_id    IN OUT transactions.transaction_id%TYPE
    );

    PROCEDURE prc_open_share_offering (
        p_company_id     IN  share_offerings.company_id%TYPE,
        p_total_shares   IN  share_offerings.total_shares%TYPE,
        p_price_per_sh   IN  share_offerings.price_per_share%TYPE,
        p_offering_id    OUT share_offerings.offering_id%TYPE
    );

    PROCEDURE prc_top_up_investor_wallet (
        p_investor_id    IN     investors.investor_id%TYPE,
        p_deposit_amount IN     NUMBER,
        p_wallet_balance IN OUT investors.wallet_balance%TYPE
    );

    PROCEDURE prc_batch_reprice_offerings (
        p_sector        IN     companies.sector%TYPE,
        p_pct_change    IN     NUMBER,
        p_updated_count IN OUT PLS_INTEGER
    );
END pkg_marketplace_core;
/
SHOW ERRORS PACKAGE pkg_marketplace_core;