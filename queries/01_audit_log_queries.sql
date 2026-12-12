-- ============================================================================
-- File: 01_audit_log_queries.sql
-- Schema: SIFA_ADMIN (GRP_20251SEN191_SIFA_MKT_DB)
-- Purpose: Useful audit trail, wallet activity, and governance review queries.
-- ============================================================================

-- 1. Recent audit log entries with investor details (if linked)
SELECT
    a.audit_id,
    a.logged_at,
    a.action_name,
    a.target_object,
    a.investor_id,
    i.full_name AS investor_name,
    a.details
FROM audit_logs a
LEFT JOIN investors i
       ON i.investor_id = a.investor_id
ORDER BY a.logged_at DESC, a.audit_id DESC;

-- 2. Count of logged actions by action_name and target_object
SELECT
    action_name,
    target_object,
    COUNT(*) AS total_events,
    MIN(logged_at) AS first_event,
    MAX(logged_at) AS last_event
FROM audit_logs
GROUP BY action_name, target_object
ORDER BY total_events DESC, action_name;

-- 3. Recent wallet top-ups and wallet transactions
SELECT
    wt.wallet_tx_id,
    wt.wallet_id,
    w.investor_id,
    i.full_name AS investor_name,
    wt.tx_type,
    wt.amount,
    wt.status,
    wt.created_at
FROM wallet_transactions wt
JOIN wallets w
       ON w.wallet_id = wt.wallet_id
JOIN investors i
       ON i.investor_id = w.investor_id
ORDER BY wt.created_at DESC, wt.wallet_tx_id DESC;

-- 4. Investors with the highest number of audited actions
SELECT
    i.investor_id,
    i.full_name,
    i.email,
    COUNT(a.audit_id) AS audit_event_count
FROM investors i
LEFT JOIN audit_logs a
       ON a.investor_id = i.investor_id
GROUP BY i.investor_id, i.full_name, i.email
ORDER BY audit_event_count DESC, i.full_name;
