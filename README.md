
# Local Company Share Marketplace (`GRP_20251SEN191_SIFA_MKT_DB`)

**Course:** INSY 8311 — Database Development with PL/SQL  
**Database & Schema:** Oracle Database 21c Pluggable Database `GRP_20251SEN191_SIFA_MKT_DB` (`SIFA_ADMIN`)  
**Application Layer:** Python / Flask Web Application (`innovation/app.py`)  
**Repository:** `sifa_20251SEN191_shareMarketplace`

---

## Table of Contents
1. [Project Overview](#project-overview)
2. [Problem Statement & Phase I Scope](#problem-statement--phase-i-scope)
3. [System Architecture & Technology Stack](#system-architecture--technology-stack)
4. [Phase II — Logical & Relational Database Design](#phase-ii--logical--relational-database-design)
5. [PL/SQL Logic, Data Integrity & Auditability](#plsql-logic-data-integrity--auditability)
6. [Core Workflows & Wallet Top-Up Sequence](#core-workflows--wallet-top-up-sequence)
7. [Visual Diagrams](#visual-diagrams)
8. [Repository Structure](#repository-structure)
9. [Setup, Execution & Live Demo Guide](#setup-execution--live-demo-guide)
10. [Testing, Limitations & Future Improvements](#testing-limitations--future-improvements)

---

## Project Overview
The **Local Company Share Marketplace** is a full-stack database and web application designed to support local share discovery, investor wallet management, share order/trade tracking, and auditable database operations. Rather than placing critical financial and balance rules solely inside front-end or application code, the system anchors core state transitions, validation, and audit logging inside **Oracle Database 21c** under the `SIFA_ADMIN` schema within the pluggable database `GRP_20251SEN191_SIFA_MKT_DB`, paired with a **Flask** web interface (`innovation/app.py`).

---

## Problem Statement & Phase I Scope
Local investors and growing companies often lack a transparent, structured, and verifiable way to track share availability, wallet balances, order/trade records, and system actions in one place.

### Stakeholders
* **Investors:** Browse listed companies and share prices, manage wallet balances (top-ups, balance checks, transaction history), and place buy/sell orders or track holdings.
* **Listed Companies:** Provide company information and offer shares on the marketplace.
* **Market Admin / Auditor:** Oversee platform activity and inspect restricted audit/reporting views.

### Core Phase I Functional Scope
* **Market Discovery:** View listed companies, ticker symbols, sectors, share counts/prices, and market overview data.
* **Investor Wallet:** Top up wallet funds, check current balances, and review wallet transaction records.
* **Share Trading:** Place buy/sell orders, settle trades, and monitor investor share holdings.
* **Governance & Audit:** Record key actions in audit logs and enforce restricted administrative/audit oversight.

### Expected Outcomes
* **Transparent Local Share Access:** Clear visibility into listed companies and share activity.
* **Reliable Wallet & Trade Records:** Consistent balances, order/transaction history, and share holdings.
* **Accountability & Auditability:** Traceable activity records and controlled access to sensitive/audit views.

---

## System Architecture & Technology Stack
* **Database Engine:** Oracle Database 21c (Pluggable Database: `GRP_20251SEN191_SIFA_MKT_DB`, Schema: `SIFA_ADMIN`)
* **Database & Admin Tooling:** Oracle SQL Developer, SQL*Plus, Oracle Enterprise Manager Express, PL/SQL (procedures, functions, cursors, triggers, views)
* **Backend & Web Framework:** Python + Flask (`innovation/app.py`)
* **Remote Preview / Tunneling (Optional Demo):** `ngrok` for temporary HTTPS access to local `localhost:5000` during live demos
* **Diagramming & Documentation:** `draw.io` (`.drawio` source files and `.png` exports), Markdown

---

## Phase II — Logical & Relational Database Design
The relational schema under `SIFA_ADMIN` models users, wallets, wallet ledger entries, listed companies, share holdings, orders, executed trades, and audit trails:

| Entity / Table | Purpose | Key Columns & Keys |
| :--- | :--- | :--- |
| `INVESTORS` | Stores investor profiles and KYC status | `investor_id` (PK), `full_name`, `email` (UK), `phone_number`, `kyc_status`, `created_at` |
| `WALLETS` | Stores each investor's wallet balance and currency | `wallet_id` (PK), `investor_id` (FK), `balance`, `currency`, `updated_at` |
| `WALLET_TRANSACTIONS` | Records wallet top-ups and balance movements | `wallet_tx_id` (PK), `wallet_id` (FK), `tx_type`, `amount`, `status`, `created_at` |
| `COMPANIES` | Stores listed local companies and share metadata | `company_id` (PK), `ticker_symbol` (UK), `company_name`, `sector`, `total_shares`, `share_price`, `listed_at` |
| `SHARE_HOLDINGS` | Tracks investor share positions per company | `holding_id` (PK), `investor_id` (FK), `company_id` (FK), `quantity`, `avg_buy_price`, `updated_at` |
| `ORDERS` | Captures buy/sell orders placed by investors | `order_id` (PK), `investor_id` (FK), `company_id` (FK), `order_type`, `quantity`, `unit_price`, `status`, `created_at` |
| `TRANSACTIONS` | Records executed/settled share trades | `trade_id` (PK), `order_id` (FK), `executed_quantity`, `executed_price`, `total_amount`, `executed_at` |
| `AUDIT_LOGS` | Captures auditable actions and event metadata | `audit_id` (PK), `investor_id` (FK), `action_name`, `target_object`, `details`, `logged_at` |

### Key Relationships
* `INVESTORS` **owns** `WALLETS` (one-to-one) and **records** wallet activity through `WALLETS` → `WALLET_TRANSACTIONS` (one-to-many).
* `INVESTORS` **holds** `SHARE_HOLDINGS` (one-to-many) and `COMPANIES` **issues** `SHARE_HOLDINGS` (one-to-many).
* `INVESTORS` **places** `ORDERS` (one-to-many) and `COMPANIES` has shares **traded_in** `ORDERS` (one-to-many).
* `ORDERS` **settles** into `TRANSACTIONS` (one-to-many).
* `INVESTORS` **triggers** `AUDIT_LOGS` entries (one-to-many) for traceability.

---

## PL/SQL Logic, Data Integrity & Auditability
* **Stored Procedures & Functions:** Encapsulate business operations (such as wallet top-ups via `PRC_TOP_UP_INVESTOR_WALLET`, order placement/execution, and balance/position calculations) with validation and exception handling.
* **Cursors & Aggregations:** Support multi-row processing and reporting/summary queries across portfolios, orders, and transactions.
* **Triggers & Audit Trail:** Automatically enforce rules or record key state changes in `AUDIT_LOGS`.
* **Restricted Views & Access Control:** Separate standard user/application operations from administrative or audit reporting views so sensitive oversight data is restricted.

---

## Core Workflows & Wallet Top-Up Sequence
A typical **Wallet Top-Up** executes across the client, web application, and Oracle PL/SQL layer:
1. The **Investor** submits a wallet top-up request from the browser.
2. **Flask (`innovation/app.py`)** receives the request and invokes `PRC_TOP_UP_INVESTOR_WALLET` in `SIFA_ADMIN`.
3. **PL/SQL** validates the request and updates the investor's balance in `WALLETS`.
4. **PL/SQL** inserts a ledger entry into `WALLET_TRANSACTIONS`.
5. **PL/SQL** writes an entry to `AUDIT_LOGS`.
6. The database commits the changes and returns status information to PL/SQL, which returns confirmation to Flask, updating the investor's displayed balance.

---

## Visual Diagrams
All source diagrams (`.drawio`) and exported images (`.png`) are stored in `Docs/diagrams/`:

* **Phase I — Requirements & Scope:**  
  ![Phase I Requirements & Scope](Docs/diagrams/phase1_requirements_scope.png)

* **Phase II — Logical Entity-Relationship Diagram (ERD):**  
  ![Phase II ERD Schema](Docs/diagrams/phase2_erd_schema.png)

* **Wallet Top-Up Sequence Diagram:**  
  ![Wallet Top-Up Sequence](Docs/diagrams/wallet_topup_sequence.png)

---

## Repository Structure
```text
sifa_20251SEN191_shareMarketplace/
├── README.md
├── innovation/
│   └── app.py                        # Flask web application
├── Docs/
│   ├── phase1_requirements_scope.md
│   ├── phase2_database_design.md
│   ├── phase3_plsql_and_app_workflow.md
│   └── diagrams/
│       ├── phase1_requirements_scope.drawio
│       ├── phase1_requirements_scope.png
│       ├── phase2_erd_schema.drawio
│       ├── phase2_erd_schema.png
│       ├── wallet_topup_sequence.drawio
│       └── wallet_topup_sequence.png
└── [SQL / PL/SQL scripts & templates/static assets]