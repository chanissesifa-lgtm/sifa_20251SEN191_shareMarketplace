/*******************************************************************************
 * Author       : Sifa Sonia Chanisse
 * Student ID   : 20251SEN191
 * Group        : Group D
 * Project Name : Local Company Share Marketplace (GRP_20251SEN191_SIFA_MKT_DB)
 * Script       : 04_prc_batch_reprice_offerings.sql
 * Purpose      : Reprice open share offerings for a given sector by a percentage
 *                using an explicit cursor, BULK COLLECT, and FORALL.
 ******************************************************************************/
CREATE OR REPLACE PROCEDURE prc_batch_reprice_offerings (
    p_sector        IN     companies.sector%TYPE,
    p_pct_change    IN     NUMBER,
    p_updated_count IN OUT PLS_INTEGER
)
IS
    TYPE t_offering_ids IS TABLE OF share_offerings.offering_id%TYPE INDEX BY PLS_INTEGER;
    TYPE t_new_prices   IS TABLE OF share_offerings.price_per_share%TYPE INDEX BY PLS_INTEGER;

    v_offering_ids  t_offering_ids;
    v_new_prices    t_new_prices;
    v_factor        NUMBER;
    v_count         PLS_INTEGER := 0;

    CURSOR cur_sector_offerings (cp_sector companies.sector%TYPE) IS
        SELECT so.offering_id,
               ROUND(so.price_per_share * (1 + (p_pct_change / 100)), 2) AS new_price
          FROM share_offerings so
          JOIN companies c
            ON c.company_id = so.company_id
         WHERE UPPER(TRIM(c.sector)) = UPPER(TRIM(cp_sector))
           AND UPPER(TRIM(so.offering_status)) IN ('OPEN', 'ACTIVE')
           FOR UPDATE OF so.price_per_share;

    ex_bad_pct      EXCEPTION;
    ex_bad_sector   EXCEPTION;
BEGIN
    SAVEPOINT sp_batch_reprice;

    IF p_sector IS NULL OR TRIM(p_sector) IS NULL THEN
        RAISE ex_bad_sector;
    END IF;

    IF p_pct_change IS NULL OR p_pct_change <= -100 THEN
        RAISE ex_bad_pct;
    END IF;

    v_factor := 1 + (p_pct_change / 100);
    IF v_factor <= 0 THEN
        RAISE ex_bad_pct;
    END IF;

    OPEN cur_sector_offerings(p_sector);
    FETCH cur_sector_offerings BULK COLLECT INTO v_offering_ids, v_new_prices;
    CLOSE cur_sector_offerings;

    IF v_offering_ids.COUNT > 0 THEN
        FORALL i IN 1 .. v_offering_ids.COUNT
            UPDATE share_offerings
               SET price_per_share = v_new_prices(i)
             WHERE offering_id = v_offering_ids(i);

        v_count := SQL%ROWCOUNT;
    END IF;

    p_updated_count := NVL(p_updated_count, 0) + v_count;
    COMMIT;

EXCEPTION
    WHEN ex_bad_sector THEN
        IF cur_sector_offerings%ISOPEN THEN
            CLOSE cur_sector_offerings;
        END IF;
        ROLLBACK TO sp_batch_reprice;
        raise_application_error(-20130, 'Sector name cannot be empty.');
    WHEN ex_bad_pct THEN
        IF cur_sector_offerings%ISOPEN THEN
            CLOSE cur_sector_offerings;
        END IF;
        ROLLBACK TO sp_batch_reprice;
        raise_application_error(-20131, 'Percentage change must result in a positive share price.');
    WHEN OTHERS THEN
        IF cur_sector_offerings%ISOPEN THEN
            CLOSE cur_sector_offerings;
        END IF;
        ROLLBACK TO sp_batch_reprice;
        raise_application_error(-20199, 'Batch reprice failed: ' || SQLERRM);
END prc_batch_reprice_offerings;
/
SHOW ERRORS PROCEDURE prc_batch_reprice_offerings;