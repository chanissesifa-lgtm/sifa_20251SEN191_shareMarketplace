# Local Company Share Marketplace (`GRP_20251SEN191_SIFA_MKT_DB`)

## 1. Identity
* **Project Title:** Local Company Share Marketplace Database System
* **Student Name:** Sifa Sonia Chanisse
* **Student ID:** `20251SEN191`
* **Group / Course:** Group D — `INSY 8311` Database Development with PL/SQL (Instructor: Eric Maniraguha)
* **PDB Name:** `GRP_20251SEN191_SIFA_MKT_DB` (Schema: `SIFA_ADMIN`)

## 2. Problem and Objectives
* **Problem Statement:** Investors and local companies need a reliable, auditable database system to manage share offerings, investor wallets, trade execution, and business rules without overselling shares, overdrafting accounts, or losing audit traceability.
* **Main Objective:** Design, implement, secure, and verify a normalized Oracle Database 21c relational and PL/SQL system for share trading, analytics, and auditing.
* **Specific Objectives:**
  1. Model business processes and normalize financial/market data from raw inputs to 3NF.
  2. Provision a dedicated PDB (`GRP_20251SEN191_SIFA_MKT_DB`), tablespaces, and `SIFA_ADMIN` schema.
  3. Implement PL/SQL functions, procedures, packages, cursors, triggers, and analytical queries.
  4. Enforce security controls, bind variables, and complete audit logging, then demonstrate a live interactive tool connected to the PDB.

## 3. Data Source
* **Raw Dataset:** `data/raw/fundamentals.csv` (see [Dataset Card](data/dataset_card.md) and [Data Dictionary](Docs/Design/data_dictionary.md)).
* **Source Link:** https://www.kaggle.com/datasets/dgawlik/nyse (NYSE fundamentals dataset)
* **License:** CC0: Public Domain (Open Data via Kaggle / SEC EDGAR 10-K filings)
* **Size:** `1.41 MB` (`1,414,934` bytes), `1,781` rows across `79` columns (collected `2026-11-23`; `1,508` null cells across 6 columns, `0` exact duplicate rows, fiscal year typo `1215.0`, and valid negative net income/EPS entries preserved).

## 4. Business Process
* **Modeling & Documentation:** Governed by the **Verified Share Purchase & Investor Allocation** workflow across Company Administrator, Retail Investor, and Oracle PL/SQL Marketplace Engine actors, documented in [Business Process Explanation](Docs/business_process/business_process_explanation.md) and [Proposal](Docs/Proposal/Local%20Company%20Share%20Marketplace%20Proposal%20.pdf).

## 5. Database Design
* **Normalization & Schema:** Normalized to 3NF across core entities (`COMPANIES`, `COMPANY_PERFORMANCE`, `INVESTORS`, `SHARE_OFFERINGS`, `TRANSACTIONS`, `AUDIT_LOG`). See [Normalization Notes](Docs/Design/normalization.md) and [Data Dictionary](Docs/Design/data_dictionary.md).
* **ERD:** Add `Docs/Design/erd.png` and reference it here once exported from your design tool.

## 6. How to Run (Execution Order)
Connect as `SYSDBA` in SQL*Plus, switch to `GRP_20251SEN191_SIFA_MKT_DB`, set `CURRENT_SCHEMA = SIFA_ADMIN`, and run scripts in order:
1. Setup & PDB/Tablespaces: `Database/Setup/01_create_pdb.sql` -> `02_create_user.sql` -> `03_tablespaces.sql` -> `04_archive_log.sql` -> `05_verify.sql`
2. DDL & Data Load: `Database/ddl/01_create_tables.sql` -> `02_constraints.sql` -> `03_indexes.sql` -> `04_views.sql` and `Database/dml/05_staging_load.sql` -> `06_clean.sql` -> `07_load_tables.sql`
3. PL/SQL Objects & Triggers: `plsql/functions/*.sql`, `plsql/procedures/*.sql`, `plsql/packages/*.sql`, `plsql/triggers/*.sql`, and `plsql/analytics/*.sql`
4. Tests & Verification: `tests/01_test_phase5_plsql.sql`, `Sql/tests/01_test_marketplace_phase5_6.sql`, and `queries/01_audit_log_queries.sql` / `queries/02_trace_and_security_tests.sql`

## 7. PL/SQL, Triggers and Security
* **Core Objects:** Includes `FNC_IS_INVESTOR_ELIGIBLE`, `FNC_GET_INVESTOR_PORTFOLIO_VALUE`, `FNC_GET_LATEST_EPS`, `FNC_CALC_TRADE_FEE`, `PKG_MARKETPLACE_CORE`, trade/offering/wallet/repricing procedures, analytical queries, and triggers (`TRG_INVESTORS_WALLET_AUDIT`, `TRG_OFFERINGS_GUARD_AUDIT`, `TRG_TRANSACTIONS_AFTER_INSERT`).
* **Security & Auditing:** Enforces business/schedule guards, logs allowed and denied actions into `AUDIT_LOG`, restricts privileges to authorized accounts, and uses bind variables / parameterized calls to prevent SQL injection.

## 8. Innovation
* **Interactive Web Console:** Built with Python (`Flask` and `oracledb`) connected to `GRP_20251SEN191_SIFA_MKT_DB` to view share offerings and `AUDIT_LOG` records and invoke `PRC_TOP_UP_INVESTOR_WALLET` while respecting database triggers. See [Innovation README](innovation/README.md).

## 9. Data Pipeline, Challenges and Future Work
* **Pipeline Diagram:** See [Data Pipeline Diagram](Docs/pipeline/data_pipeline.png) covering all 8 stages from raw data ingestion to final results and presentation.
* **Challenges & Solutions:** Handled `1,508` missing values, scientific-notation numbers, and the `1215.0` year anomaly during ETL cleaning; resolved container context (`CDB$ROOT` vs. `GRP_20251SEN191_SIFA_MKT_DB`) checks; and fixed `ORA-02290` check constraint violations in `TRG_TRANSACTIONS_AFTER_INSERT` by recording `'INSERT'` in `ACTION_TYPE` while capturing `'BUY'`/`'SELL'` details in `ACTION_DETAILS`.
* **Future Work:** Add role-based application users, automated scheduled jobs (`DBMS_SCHEDULER`), and richer portfolio/market charts in the web console.

## 10. References (APA Format)
* Gawlik, D. (2017). *New York Stock Exchange (NYSE) fundamentals dataset* [Data set]. Kaggle. https://www.kaggle.com/datasets/dgawlik/nyse
* Oracle Corporation. (2021). *Oracle Database SQL Language Reference, 21c* and *PL/SQL Language Reference, 21c*. https://docs.oracle.com/en/database/oracle/oracle-database/21/
