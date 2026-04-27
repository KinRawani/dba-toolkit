-- ============================================================
-- MySQL Replication Health Check
-- Author: Kinnari Rawani | DBA Toolkit
-- Description: Monitor replication status, lag, and errors
--              for Master-Slave and Master-Master setups
-- ============================================================

-- ------------------------------------------------------------
-- 1. REPLICATION STATUS OVERVIEW (run on replica)
-- ------------------------------------------------------------
SHOW REPLICA STATUS\G

-- Critical fields to verify:
--   Replica_IO_Running:       Yes  (IO thread pulling binlogs from source)
--   Replica_SQL_Running:      Yes  (SQL thread applying events)
--   Seconds_Behind_Source:    0    (replication lag in seconds)
--   Last_IO_Error:            ''   (must be empty)
--   Last_SQL_Error:           ''   (must be empty)
--   Source_Host:                   (confirm correct source)
--   Relay_Log_Space:               (watch for excessive growth)

-- ------------------------------------------------------------
-- 2. REPLICATION LAG MONITORING
-- ------------------------------------------------------------
SELECT
    CHANNEL_NAME,
    SERVICE_STATE,
    LAST_ERROR_NUMBER,
    LAST_ERROR_MESSAGE,
    LAST_ERROR_TIMESTAMP
FROM performance_schema.replication_connection_status;

SELECT
    CHANNEL_NAME,
    SERVICE_STATE,
    LAST_APPLIED_TRANSACTION_ORIGINAL_COMMIT_TIMESTAMP,
    LAST_APPLIED_TRANSACTION_IMMEDIATE_COMMIT_TIMESTAMP,
    APPLYING_TRANSACTION
FROM performance_schema.replication_applier_status_by_worker;

-- ------------------------------------------------------------
-- 3. SECONDS BEHIND SOURCE (quick lag check)
-- ------------------------------------------------------------
SELECT
    CHANNEL_NAME,
    SERVICE_STATE,
    COUNT_RECEIVED_HEARTBEATS,
    LAST_HEARTBEAT_TIMESTAMP
FROM performance_schema.replication_connection_status;

-- ------------------------------------------------------------
-- 4. BINARY LOG STATUS (run on source)
-- ------------------------------------------------------------
SHOW BINARY LOG STATUS\G
SHOW BINARY LOGS;

-- Check current binlog file and position
-- Used to verify replica is in sync with source

-- ------------------------------------------------------------
-- 5. ACTIVE REPLICATION CHANNELS
-- ------------------------------------------------------------
SELECT
    CHANNEL_NAME,
    HOST,
    PORT,
    USER,
    SOURCE_UUID,
    SERVICE_STATE
FROM performance_schema.replication_connection_configuration;

-- ------------------------------------------------------------
-- 6. REPLICATION APPLIER STATUS (per worker thread)
-- ------------------------------------------------------------
SELECT
    CHANNEL_NAME,
    WORKER_ID,
    SERVICE_STATE,
    LAST_ERROR_NUMBER,
    LAST_ERROR_MESSAGE
FROM performance_schema.replication_applier_status_by_worker
WHERE SERVICE_STATE != 'OFF';

-- ------------------------------------------------------------
-- 7. DETECT REPLICATION ERRORS QUICKLY
-- ------------------------------------------------------------
SELECT
    *
FROM performance_schema.replication_applier_status_by_worker
WHERE LAST_ERROR_NUMBER != 0;

-- If rows returned: replication has errors — investigate immediately

-- ------------------------------------------------------------
-- 8. GROUP REPLICATION STATUS (if using Group Replication)
-- ------------------------------------------------------------
SELECT
    MEMBER_ID,
    MEMBER_HOST,
    MEMBER_PORT,
    MEMBER_STATE,
    MEMBER_ROLE
FROM performance_schema.replication_group_members;

-- MEMBER_STATE should be ONLINE for all members
-- MEMBER_ROLE: PRIMARY (one) or SECONDARY (rest)

-- ------------------------------------------------------------
-- 9. REPLICATION THREAD STATUS
-- ------------------------------------------------------------
SELECT
    id,
    user,
    host,
    command,
    state,
    time
FROM information_schema.processlist
WHERE user = 'system user'
ORDER BY time DESC;

-- Should see:
--   state: Waiting for source to send event  (IO thread healthy)
--   state: Replica has read all relay log    (SQL thread caught up)

-- ------------------------------------------------------------
-- 10. PURGE OLD BINARY LOGS (source maintenance)
-- ------------------------------------------------------------
-- SAFETY: Only run after confirming all replicas have consumed logs
-- Check replica positions first using SHOW REPLICA STATUS

-- PURGE BINARY LOGS BEFORE DATE_SUB(NOW(), INTERVAL 7 DAY);
-- or
-- PURGE BINARY LOGS TO 'binlog.000050';
