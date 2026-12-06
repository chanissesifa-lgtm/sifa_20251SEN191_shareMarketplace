# Phase VI Report: PL/SQL Business Logic, Triggers & Audit Verification

**Project:** Local Company Share Marketplace (`GRP_20251SEN191_SIFA_MKT_DB`)  
**Schema:** `SIFA_ADMIN`  
**Student:** Sifa Sonia Chanisse (`20251SEN191`)

---

## 1. Summary of Implemented PL/SQL Objects
All 13 core PL/SQL objects in `SIFA_ADMIN` compiled cleanly with `STATUS = VALID`:

| Object Name | Object Type | Status | Purpose |
| :--- | :--- | :--- | :--- |
| `FNC_IS_INVESTOR_ELIGIBLE` | FUNCTION | VALID | Validates investor KYC status and account eligibility |
| `FNC_GET_INVESTOR_PORTFOLIO_VALUE` | FUNCTION | VALID | Calculates total market value of an investor's holdings |
| `FNC_GET_LATEST_EPS` | FUNCTION | VALID | Retrieves latest earnings per share for a company |
| `FNC_CALC_TRADE_FEE` | FUNCTION | VALID | Computes transaction fee for BUY/SELL trades |
| `PKG_MARKETPLACE_CORE` | PACKAGE / PACKAGE BODY | VALID | Encapsulates core trading, offering, and portfolio routines |
| `PRC_OPEN_SHARE_OFFERING` | PROCEDURE | VALID | Opens new company share offerings with validation guards |
| `PRC_RECORD_SHARE_TRADE` | PROCEDURE | VALID | Executes BUY/SELL trades, updates wallet & share availability |
| `PRC_TOP_UP_INVESTOR_WALLET` | PROCEDURE | VALID | Credits funds to an investor wallet |
| `PRC_BATCH_REPRICE_OFFERINGS` | PROCEDURE | VALID | Updates offering prices in bulk |
| `TRG_INVESTORS_WALLET_AUDIT` | TRIGGER | VALID | Logs wallet balance updates and blocks negative balances |
| `TRG_OFFERINGS_GUARD_AUDIT` | TRIGGER | VALID | Audits offering availability/price changes and enforces rules |
| `TRG_TRANSACTIONS_AFTER_INSERT` | TRIGGER | VALID | Records completed trades in `AUDIT_LOG` under `INSERT` |

---

## 2. Trigger Constraint Resolution (`ORA-02290`)
During trade testing, inserting into `TRANSACTIONS` triggered an `ORA-02290` check constraint violation on `AUDIT_LOG.ACTION_TYPE`, which restricts values to `'INSERT'`, `'UPDATE'`, or `'DELETE'`.  
* **Fix:** Updated `TRG_TRANSACTIONS_AFTER_INSERT` to pass `'INSERT'` as `ACTION_TYPE` while preserving `'BUY'` or `'SELL'` inside `ACTION_DETAILS`.

---

## 3. Functional & Negative Testing Verification
* **Negative Guard Tests:** Confirmed `TRG_INVESTORS_WALLET_AUDIT` rejects negative wallet updates and `PRC_RECORD_SHARE_TRADE` rejects over-balance `BUY` orders.
* **End-to-End Trade Execution:** Executed a `BUY` order (`TRANSACTION_ID = 301`) and a `SELL` order (`TRANSACTION_ID = 302`) on `OFFERING_ID = 153`, verifying synchronized wallet updates, share availability adjustments, and `AUDIT_LOG` entries (`AUDIT_ID` `1755`–`1760`).

---

## 4. Verification Screenshots
* **Valid PL/SQL Objects (`ALL_OBJECTS`):**  
  ![Valid PL/SQL Objects](screenshots/01_valid_plsql_objects.png)
* **Live Trades & Audit Log Verification:**  
  ![Trades and Audit Log](screenshots/02_trades_and_audit_log.png)
