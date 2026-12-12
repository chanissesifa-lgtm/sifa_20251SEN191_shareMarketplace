-- 1. Recent audit log entries with investor details (when linked)
SELECT
    a.audit_id,
    a.table_name,
    a.action_type,
    a.record_key,
    a.investor_id,
    i.full_name AS investor_name,
    a.action_details
FROM audit_log a
LEFT JOIN investors i
       ON i.investor_id = a.investor_id
ORDER BY a.audit_id DESC
FETCH FIRST 20 ROWS ONLY;

-- 2. Count of logged actions by table_name and action_type
SELECT
    table_name,
    action_type,
    COUNT(*) AS total_events
FROM audit_log
GROUP BY table_name, action_type
ORDER BY total_events DESC, table_name, action_type;

-- 3. Investors with the highest number of audited actions
SELECT
    i.investor_id,
    i.full_name,
    i.email,
    COUNT(a.audit_id) AS audit_event_count
FROM investors i
LEFT JOIN audit_log a
       ON a.investor_id = i.investor_id
GROUP BY i.investor_id, i.full_name, i.email
ORDER BY audit_event_count DESC, i.full_name;