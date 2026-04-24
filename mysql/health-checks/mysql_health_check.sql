-- ============================================================
-- MySQL Health Check Queries
-- Author: Kinnari Rawani | DBA Toolkit
-- Description: Production health check queries for MySQL 8.0+
--              Covers connections, replication, InnoDB, slow queries
-- ============================================================

-- ------------------------------------------------------------
-- 1. DATABASE SIZE OVERVIEW
-- ------------------------------------------------------------
SELECT
    table_schema AS database_name,
    ROUND(SUM(data_length + index_length) / 1024 / 1024, 2) AS size_mb
FROM information_schema.tables
GROUP BY table_schema
ORDER BY size_mb DESC;

-- ------------------------------------------------------------
-- 2. ACTIVE CONNECTIONS & PROCESS LIST
-- ------------------------------------------------------------
SELECT
    id,
    user,
    host,
    db,
    command,
    time AS seconds,
    state,
    LEFT(info, 100) AS query_snippet
FROM information_schema.processlist
WHERE command != 'Sleep'
ORDER BY time DESC;

-- ------------------------------------------------------------
-- 3. MAX CONNECTIONS UTILIZATION
-- ------------------------------------------------------------
SHOW VARIABLES LIKE 'max_connections';
SHOW STATUS LIKE 'Max_used_connections';
SHOW STATUS LIKE 'Threads_connected';

-- ------------------------------------------------------------
-- 4. REPLICATION STATUS (run on replica)
-- ------------------------------------------------------------
SHOW REPLICA STATUS\G

-- Key fields to check:
--   Replica_IO_Running: Yes
--   Replica_SQL_Running: Yes
--   Seconds_Behind_Source: 0 (or low)
--   Last_IO_Error: (should be empty)
--   Last_SQL_Error: (should be empty)

-- ------------------------------------------------------------
-- 5. INNODB ENGINE STATUS SUMMARY
-- ------------------------------------------------------------
SHOW ENGINE INNODB STATUS\G

-- ------------------------------------------------------------
-- 6. TOP TABLES BY ROW COUNT
-- ------------------------------------------------------------
SELECT
    table_schema,
    table_name,
    table_rows,
    ROUND((data_length + index_length) / 1024 / 1024, 2) AS size_mb
FROM information_schema.tables
WHERE table_schema NOT IN ('information_schema', 'performance_schema', 'mysql', 'sys')
ORDER BY table_rows DESC
LIMIT 20;

-- ------------------------------------------------------------
-- 7. SLOW QUERY COUNT (since last restart)
-- ------------------------------------------------------------
SHOW STATUS LIKE 'Slow_queries';
SHOW VARIABLES LIKE 'slow_query_log';
SHOW VARIABLES LIKE 'long_query_time';

-- ------------------------------------------------------------
-- 8. INNODB BUFFER POOL HIT RATIO
-- ------------------------------------------------------------
SELECT
    ROUND(
        (1 - (
            (SELECT variable_value FROM performance_schema.global_status WHERE variable_name = 'Innodb_buffer_pool_reads')
            /
            (SELECT variable_value FROM performance_schema.global_status WHERE variable_name = 'Innodb_buffer_pool_read_requests')
        )) * 100, 2
    ) AS buffer_pool_hit_ratio_pct;

-- Target: > 99%
-- Below 95% = consider increasing innodb_buffer_pool_size

-- ------------------------------------------------------------
-- 9. OPEN TABLES & TABLE CACHE
-- ------------------------------------------------------------
SHOW STATUS LIKE 'Open_tables';
SHOW STATUS LIKE 'Opened_tables';
SHOW VARIABLES LIKE 'table_open_cache';

-- ------------------------------------------------------------
-- 10. UPTIME
-- ------------------------------------------------------------
SHOW STATUS LIKE 'Uptime';
-- Value is in seconds. Divide by 86400 for days.
