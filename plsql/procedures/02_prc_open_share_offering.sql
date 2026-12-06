/*******************************************************************************
 * Author       : Sifa Sonia Chanisse
 * Student ID   : 20251SEN191
 * Group        : Group D
 * Project Name : Local Company Share Marketplace (GRP_20251SEN191_SIFA_MKT_DB)
 * Script       : 02_prc_open_share_offering.sql
 * Purpose      : Create and open a new share offering for a company and return
 *                the newly generated offering ID.
 ******************************************************************************/
CREATE OR REPLACE PROCEDURE prc_open_share_offering (
    p_company_id     IN  share_offerings.company_id%TYPE,
    p_total_shares   IN  share_offerings.total_shares%TYPE,
    p_price_per_sh   IN  share_offerings.price_per_share%TYPE,
    p_offering_id    OUT share_offerings.offering_id%TYPE
)
IS
    v_company_id     companies.company_id%TYPE;
    v_ticker_symbol  companies.ticker_symbol%TYPE;
    v_new_id         share_offerings.offering_id%TYPE;
    v_offering_code  share_offerings.offering_code%TYPE;
    ex_bad_offering  EXCEPTION;
BEGIN
    SAVEPOINT sp_open_offering;

    IF p_company_id IS NULL OR p_company_id <= 0
       OR p_total_shares IS NULL OR p_total_shares <= 0
       OR p_price_per_sh IS NULL OR p_price_per_sh <= 0 THEN
        RAISE ex_bad_offering;
    END IF;

    SELECT company_id, ticker_symbol
      INTO v_company_id, v_ticker_symbol
      FROM companies
     WHERE company_id = p_company_id;

    SELECT NVL(MAX(offering_id), 0) + 1
      INTO v_new_id
      FROM share_offerings;

    v_offering_code := SUBSTR(UPPER(TRIM(v_ticker_symbol)), 1, 10) || '-OFF-' || LPAD(v_new_id, 4, '0');

    INSERT INTO share_offerings (
        offering_id,
        company_id,
        offering_code,
        total_shares,
        available_shares,
        price_per_share,
        offering_status,
        opened_at
    ) VALUES (
        v_new_id,
        v_company_id,
        v_offering_code,
        p_total_shares,
        p_total_shares,
        ROUND(p_price_per_sh, 2),
        'OPEN',
        SYSDATE
    );

    p_offering_id := v_new_id;
    COMMIT;

EXCEPTION
    WHEN ex_bad_offering THEN
        ROLLBACK TO sp_open_offering;
        raise_application_error(-20110, 'Company ID, total shares, and price per share must all be positive.');
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_open_offering;
        raise_application_error(-20111, 'Company ID ' || p_company_id || ' was not found.');
    WHEN OTHERS THEN
        ROLLBACK TO sp_open_offering;
        raise_application_error(-20199, 'Failed to open share offering: ' || SQLERRM);
END prc_open_share_offering;
/
SHOW ERRORS PROCEDURE prc_open_share_offering;