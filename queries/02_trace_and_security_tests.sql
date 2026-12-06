-- ============================================================================
-- Student Name : Sifa Sonia Chanisse
-- Student ID   : 20251SEN191
-- Group        : INSY 8311
-- Project Name : GRP_20251SEN191_SIFA_MKT_DB (Local Company Share Marketplace)
-- File         : queries/02_trace_and_security_tests.sql
-- Purpose      : Security, bind-variable, and audit log verification queries
-- ============================================================================

ALTER SESSION SET CONTAINER = GRP_20251SEN191_SIFA_MKT_DB;
ALTER SESSION SET CURRENT_SCHEMA = SIFA_ADMIN;

-- 1. Inspect recent AUDIT_LOG entries (including allowed and denied operations)
SELECT audit_id,
       investor_id,
       table_name,
       action_type,
       record_key,
       action_details
  FROM audit_log
 ORDER BY audit_id DESC
 FETCH FIRST 20 ROWS ONLY;

-- 2. Bind-variable lookup example (prevents SQL injection via string concatenation)
VARIABLE b_investor_id NUMBER
EXEC :b_investor_id := 1;

SELECT investor_id, wallet_balance, kyc_status
  FROM investors
 WHERE investor_id = :b_investor_id;

-- 3. Verify valid objects and triggers in SIFA_ADMIN
SELECT object_name, object_type, status
  FROM all_objects
 WHERE owner = 'SIFA_ADMIN'
   AND status <> 'VALID'
 ORDER BY object_type, object_name;
