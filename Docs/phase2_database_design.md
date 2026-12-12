# Phase II — Logical & Relational Database Design

## 1. Schema & Environment
* **Pluggable Database (PDB):** `GRP_20251SEN191_SIFA_MKT_DB`
* **Schema:** `SIFA_ADMIN` (Oracle Database 21c)

## 2. Core Entities & Relationships
* `INVESTORS` (`investor_id` PK, `email` UK) — owns `WALLETS` (`wallet_id` PK, `investor_id` FK), holds `SHARE_HOLDINGS`, places `ORDERS`, triggers `AUDIT_LOGS`.
* `WALLETS` — records balance movements in `WALLET_TRANSACTIONS` (`wallet_tx_id` PK, `wallet_id` FK).
* `COMPANIES` (`company_id` PK, `ticker_symbol` UK) — issues `SHARE_HOLDINGS` (`holding_id` PK) and has shares traded in `ORDERS` (`order_id` PK).
* `ORDERS` — settles into executed trades in `TRANSACTIONS` (`trade_id` PK, `order_id` FK).
* `AUDIT_LOGS` (`audit_id` PK, `investor_id` FK) — tracks key system/user actions for auditability.

## 3. Related Design Files
* `Docs/Design/normalization.md`
* `Docs/Design/data_dictionary.md`
* `Docs/diagrams/phase2_erd_schema.drawio`
* `Docs/diagrams/phase2_erd_schema.png`
