
# Phase V — PL/SQL Development Design (`plsql/README.md`)

* **Student:** Sifa Sonia Chanisse
* **Student ID:** 20251SEN191
* **Group:** Group D
* **Course:** INSY 8311 — Database Development with PL/SQL (Instructor: Eric Maniraguha)
* **Project Name:** Local Company Share Marketplace
* **PDB & Schema:** `GRP_20251SEN191_SIFA_MKT_DB` (`SIFA_ADMIN`)

## 1. Business Problems Solved & Why Logic Lives in the Database
* `PRC_RECORD_SHARE_TRADE` (`IN`, `OUT`, `IN OUT`): Executes buy/sell orders, validates eligibility and share supply, updates `INVESTORS.WALLET_BALANCE` and `SHARE_OFFERINGS.AVAILABLE_SHARES`, inserts into `TRANSACTIONS`, and writes to `AUDIT_LOG`.
* `PRC_OPEN_SHARE_OFFERING` (`IN`, `OUT`): Opens a validated share offering for an active company and returns the new `offering_id`.
* `PRC_TOP_UP_INVESTOR_WALLET` (`IN`, `IN OUT`): Credits a verified deposit to an investor's wallet (`IN OUT` balance) and logs it in `AUDIT_LOG`.
* `PRC_BATCH_REPRICE_OFFERINGS` (`IN`, `IN OUT`): Adjusts open offering prices across a sector by a percentage using an explicit cursor with `BULK COLLECT` and `FORALL`, returning updated row count.
* `FNC_GET_INVESTOR_PORTFOLIO_VALUE`: Calculates total portfolio value (wallet balance plus current offering/position value).
* `FNC_IS_INVESTOR_ELIGIBLE`: Validates `KYC_STATUS = 'VERIFIED'` and sufficient balance/supply before executing a trade.
* `FNC_GET_LATEST_EPS`: Looks up the latest `EARNINGS_PER_SHARE` for a company from `COMPANY_PERFORMANCE`.
* `FNC_CALC_TRADE_FEE`: Calculates marketplace transaction fees by amount and investor type (`INDIVIDUAL` vs. `INSTITUTIONAL`).
* `PKG_MARKETPLACE_CORE`: Groups public subprograms while keeping private helpers (`PRV_WRITE_AUDIT`, `PRV_VALIDATE_POSITIVE`) inside the package body.

Keeping this logic inside Oracle PL/SQL enforces a single source of truth across any client, prevents race conditions or partial writes on balances/shares, and avoids extra client-server round trips during bulk operations.

## 2. Resilience to Column Data Type or Size Changes
* All variables, parameters, and cursor fields use anchored types (`%TYPE` and `%ROWTYPE`), such as `investors.wallet_balance%TYPE`, `share_offerings.available_shares%TYPE`, and `company_performance.earnings_per_share%TYPE`.
* `INSERT` and `SELECT` statements list columns explicitly so widening columns or adding columns later does not break existing code.

## 3. Avoiding Hardcoded Mutable Values
* Fee rates, thresholds, and domain status constants (`'VERIFIED'`, `'OPEN'`, `'BUY'`, `'SELL'`) are defined as named constants in `PKG_MARKETPLACE_CORE` rather than scattered literals.

## 4. Oracle Errors & User-Friendly Error Messages
* Predefined exceptions (`NO_DATA_FOUND`, `TOO_MANY_ROWS`, `VALUE_ERROR`, `INVALID_NUMBER`, `ZERO_DIVIDE`, `DUP_VAL_ON_INDEX`) and constraint errors (`-02290`, `-02291`) are caught and translated into clear user messages.
* Custom business rules raise explicit `RAISE_APPLICATION_ERROR` (`-20001` to `-20999`) messages for unverified KYC, invalid trade type, insufficient wallet balance, or insufficient available shares.

## 5. Where `COMMIT` Happens (and `ROLLBACK` / `SAVEPOINT`)
* Multi-step procedures set a `SAVEPOINT` before modifying tables, issue `ROLLBACK TO <savepoint>` on error so partial changes never persist, and `COMMIT` only when the full unit succeeds.
* Functions never `COMMIT` or `ROLLBACK`, avoiding `ORA-14551` when called from SQL and preserving caller transaction control.

## 6. Business Value of Window-Function Queries (`plsql/analytics/`)
* Sector ranking (`RANK()` / `DENSE_RANK()`): Identifies top companies by revenue/EPS per sector for listing and investor focus.
* Period-over-period growth (`LAG()`): Compares current vs. prior fiscal year revenue and net income to spot momentum or slowdowns.
* Cumulative trade volume (`SUM() OVER (...)`): Tracks running trade totals per investor over time.
* Offering vs. sector benchmark (`AVG() OVER (...)` / `ROW_NUMBER()`): Compares offering prices against sector averages and isolates each company's latest financial snapshot.

## 7. Proving Every Object Compiled Without Errors
* Query `USER_ERRORS` (`SELECT name, type, line, position, text FROM user_errors;`) to confirm zero compilation errors.
* Query `USER_OBJECTS` (`SELECT object_name, object_type, status FROM user_objects WHERE object_type IN ('PROCEDURE','FUNCTION','PACKAGE','PACKAGE BODY');`) to verify `STATUS = 'VALID'`.

## 8. Naming Conventions & Why They Matter
* Procedures: `PRC_<VERB>_<NOUN>`
* Functions: `FNC_<VERB>_<NOUN>`
* Packages: `PKG_<DOMAIN>_<SCOPE>`
* Private helpers: `PRV_<VERB>_<NOUN>`
* Cursors: `CUR_<ENTITY>_<PURPOSE>`
* Exceptions: `EX_<CONDITION>`
* Parameters & variables: `p_<name>`, `v_<name>`, `c_<name>` / `gc_<name>`

Consistent naming prevents identifier collisions with table columns, makes code easy to read, and speeds up reviews and debugging.


