-- =============================================
-- 流转记录哈希链（防篡改）
-- 数据库：nongyeplus
-- 说明：脚本可重复执行（先查 information_schema 再决定是否 ALTER）
-- 历史数据保持 NULL（前端标记为“待上链”），新记录入库时由 TraceChainService 盖章
-- =============================================

USE nongyeplus;

SET @has_prev := (SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'trace_record' AND COLUMN_NAME = 'prev_hash');
SET @ddl := IF(@has_prev = 0,
    'ALTER TABLE trace_record ADD COLUMN prev_hash VARCHAR(64) NULL COMMENT ''上一条记录的哈希（链首为 GENESIS）'' AFTER remark',
    'SELECT 1');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @has_hash := (SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'trace_record' AND COLUMN_NAME = 'record_hash');
SET @ddl := IF(@has_hash = 0,
    'ALTER TABLE trace_record ADD COLUMN record_hash VARCHAR(64) NULL COMMENT ''本条记录的 SHA-256 哈希'' AFTER prev_hash',
    'SELECT 1');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SELECT COLUMN_NAME, COLUMN_TYPE, COLUMN_COMMENT
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'trace_record'
  AND COLUMN_NAME IN ('prev_hash', 'record_hash');