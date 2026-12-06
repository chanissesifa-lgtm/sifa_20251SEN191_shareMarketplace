
/*******************************************************************************
 * Author       : Sifa Sonia Chanisse
 * Student ID   : 20251SEN191
 * Group        : Group D
 * Project Name : Local Company Share Marketplace (GRP_20251SEN191_SIFA_MKT_DB)
 * Script       : 03_fnc_get_latest_eps.sql
 * Purpose      : Look up the most recent Earnings Per Share (EPS) for a company
 *                from COMPANY_PERFORMANCE.
 ******************************************************************************/
CREATE OR REPLACE FUNCTION fnc_get_latest_eps (
    p_company_id IN companies.company_id%TYPE
) RETURN NUMBER
IS
    v_latest_eps company_performance.earnings_per_share%TYPE;
BEGIN
    IF p_company_id IS NULL OR p_company_id <= 0 THEN
        raise_application_error(-20004, 'Company ID must be a positive number.');
    END IF;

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
/
SHOW ERRORS FUNCTION fnc_get_latest_eps;