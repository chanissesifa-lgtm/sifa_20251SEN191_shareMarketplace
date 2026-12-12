# Phase III — PL/SQL Logic & Application Workflow

## 1. Application & Database Integration
* **Web Application:** Flask app in `innovation/app.py`
* **Database Logic:** PL/SQL packages, procedures, functions, and triggers under `SIFA_ADMIN` in `GRP_20251SEN191_SIFA_MKT_DB`

## 2. Wallet Top-Up Flow
1. Investor submits a wallet top-up request in the browser.
2. Flask (`innovation/app.py`) invokes `PRC_TOP_UP_INVESTOR_WALLET` in `SIFA_ADMIN`.
3. PL/SQL validates and updates `WALLETS`, inserts into `WALLET_TRANSACTIONS`, and writes to `AUDIT_LOGS`.
4. Database commits and returns confirmation status through Flask to the investor.

## 3. Visual & Code References
* Sequence diagram: `Docs/diagrams/wallet_topup_sequence.drawio` and `Docs/diagrams/wallet_topup_sequence.png`
* PL/SQL routines: `plsql/packages/`, `plsql/procedures/`, `plsql/functions/`, `plsql/triggers/`
