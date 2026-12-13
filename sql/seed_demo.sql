-- =============================================
-- 安溯·知源 VeriTrace 演示种子数据（国赛评审用）
-- 数据库：nongyeplus
-- 说明：脚本以 batch_no 前缀 BATCH2026D 标识演示批次，可重复执行（先清理再写入）
--       溯源记录的哈希列留空，执行后在「管理端-溯源查询」点“补链”或调用
--       POST /api/admin/trace/chain-backfill?batchId=xx 由服务端统一上链
-- =============================================

USE nongyeplus;
SET NAMES utf8mb4;

-- ---------- 1. 农户账号 ----------
INSERT INTO sys_user (username, password, real_name, role, phone, address, status, deleted)
SELECT 'wangchunmei', password, '汪春梅', 'farmer', '13907930001', '江西省上饶市铅山县汪二镇', 1, 0
FROM sys_user WHERE username = 'farmer01'
ON DUPLICATE KEY UPDATE real_name = VALUES(real_name), address = VALUES(address);
INSERT INTO sys_user (username, password, real_name, role, phone, address, status, deleted)
SELECT 'chenzhiqiang', password, '陈志强', 'farmer', '13907930002', '江西省上饶市婺源县紫阳镇', 1, 0
FROM sys_user WHERE username = 'farmer01'
ON DUPLICATE KEY UPDATE real_name = VALUES(real_name), address = VALUES(address);
INSERT INTO sys_user (username, password, real_name, role, phone, address, status, deleted)
SELECT 'liuhaitao', password, '刘海涛', 'farmer', '13907930003', '江西省上饶市鄱阳县鄱阳镇', 1, 0
FROM sys_user WHERE username = 'farmer01'
ON DUPLICATE KEY UPDATE real_name = VALUES(real_name), address = VALUES(address);
INSERT INTO sys_user (username, password, real_name, role, phone, address, status, deleted)
SELECT 'zhouguifang', password, '周桂芳', 'farmer', '13907930004', '江西省上饶市广信区皂头镇', 1, 0
FROM sys_user WHERE username = 'farmer01'
ON DUPLICATE KEY UPDATE real_name = VALUES(real_name), address = VALUES(address);

-- ---------- 2. 清理旧演示数据（只删演示批次） ----------
DELETE fl FROM farming_log fl JOIN crop_batch b ON fl.batch_id = b.id WHERE b.batch_no LIKE 'BATCH2026D%';
DELETE dr FROM detection_report dr JOIN crop_batch b ON dr.batch_id = b.id WHERE b.batch_no LIKE 'BATCH2026D%';
DELETE tr FROM trace_record tr JOIN crop_batch b ON tr.batch_id = b.id WHERE b.batch_no LIKE 'BATCH2026D%';
DELETE sl FROM scan_log sl JOIN crop_batch b ON sl.batch_id = b.id WHERE b.batch_no LIKE 'BATCH2026D%';
DELETE FROM complaint WHERE query_code LIKE 'QC26D%';
DELETE FROM crop_batch WHERE batch_no LIKE 'BATCH2026D%';

-- ---------- 3. 批次（42 批，2026-09 ~ 2026-12，覆盖种植中/已采收/已售罄） ----------
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D001', u.id, '黄瓜', '津优35号', '江西省上饶市铅山县汪二镇', '2026-07-04', '2026-09-07',
       '2026-09-07', 800.00,
       'SOLD', 'TZ26D100001', NULL, 0, 1, 4.20, 800.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'wangchunmei';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D002', u.id, '西红柿', '粉冠一号', '江西省上饶市婺源县紫阳镇', '2026-06-07', '2026-09-10',
       '2026-09-10', 950.00,
       'SOLD', 'TZ26D100138', NULL, 0, 1, 5.60, 950.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'chenzhiqiang';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D003', u.id, '辣椒', '螺丝椒', '江西省上饶市鄱阳县鄱阳镇', '2026-06-25', '2026-09-13',
       '2026-09-13', 1100.00,
       'SOLD', 'TZ26D100275', NULL, 0, 1, 6.80, 1100.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'liuhaitao';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D004', u.id, '茄子', '紫长茄', '江西省上饶市广信区皂头镇', '2026-06-23', '2026-09-16',
       '2026-09-16', 1250.00,
       'SOLD', 'TZ26D100412', NULL, 0, 1, 4.80, 1250.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'zhouguifang';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D005', u.id, '南瓜', '南冠一号', '江西省上饶市信州区沙溪镇', '2026-06-21', '2026-09-19',
       '2026-09-19', 1400.00,
       'SOLD', 'TZ26D100549', NULL, 0, 1, 3.20, 1400.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'farmer01';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D006', u.id, '玉米', '甜糯208', '江西省上饶市玉山县樟村镇', '2026-07-09', '2026-09-22',
       '2026-09-22', 1550.00,
       'SOLD', 'TZ26D100686', NULL, 0, 1, 3.80, 1550.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'farmer02';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D007', u.id, '豇豆', '之豇28-2', '江西省上饶市弋阳县圭峰镇', '2026-07-27', '2026-09-25',
       '2026-09-25', 800.00,
       'SOLD', 'TZ26D100823', NULL, 0, 1, 7.50, 800.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'farmer03';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D008', u.id, '小白菜', '上海青', '江西省上饶市铅山县汪二镇', '2026-08-24', '2026-09-28',
       '2026-09-28', 950.00,
       'SOLD', 'TZ26D100960', NULL, 0, 1, 3.00, 950.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'wangchunmei';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D009', u.id, '红薯', '烟薯25', '江西省上饶市婺源县紫阳镇', '2026-06-13', '2026-10-01',
       '2026-10-01', 1100.00,
       'SOLD', 'TZ26D101097', NULL, 0, 1, 5.20, 1100.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'chenzhiqiang';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D010', u.id, '北瓜', '北瓜一号', '江西省上饶市鄱阳县鄱阳镇', '2026-07-08', '2026-10-04',
       '2026-10-04', 1250.00,
       'SOLD', 'TZ26D101234', NULL, 0, 1, 2.90, 1250.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'liuhaitao';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D011', u.id, '黄瓜', '津优35号', '江西省上饶市广信区皂头镇', '2026-08-03', '2026-10-07',
       '2026-10-07', 1400.00,
       'SOLD', 'TZ26D101371', NULL, 0, 1, 4.20, 1400.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'zhouguifang';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D012', u.id, '西红柿', '粉冠一号', '江西省上饶市信州区沙溪镇', '2026-07-07', '2026-10-10',
       '2026-10-10', 1550.00,
       'SOLD', 'TZ26D101508', NULL, 0, 1, 5.60, 1550.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'farmer01';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D013', u.id, '辣椒', '螺丝椒', '江西省上饶市玉山县樟村镇', '2026-07-25', '2026-10-13',
       '2026-10-13', 800.00,
       'SOLD', 'TZ26D101645', NULL, 0, 1, 6.80, 800.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'farmer02';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D014', u.id, '茄子', '紫长茄', '江西省上饶市弋阳县圭峰镇', '2026-07-23', '2026-10-16',
       '2026-10-16', 950.00,
       'SOLD', 'TZ26D101782', NULL, 0, 1, 4.80, 950.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'farmer03';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D015', u.id, '南瓜', '南冠一号', '江西省上饶市铅山县汪二镇', '2026-07-21', '2026-10-19',
       '2026-10-19', 1100.00,
       'SOLD', 'TZ26D101919', NULL, 0, 1, 3.20, 1100.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'wangchunmei';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D016', u.id, '玉米', '甜糯208', '江西省上饶市婺源县紫阳镇', '2026-08-08', '2026-10-22',
       '2026-10-22', 1250.00,
       'SOLD', 'TZ26D102056', NULL, 0, 1, 3.80, 1250.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'chenzhiqiang';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D017', u.id, '豇豆', '之豇28-2', '江西省上饶市鄱阳县鄱阳镇', '2026-08-26', '2026-10-25',
       '2026-10-25', 1400.00,
       'SOLD', 'TZ26D102193', NULL, 0, 1, 7.50, 1400.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'liuhaitao';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D018', u.id, '小白菜', '上海青', '江西省上饶市广信区皂头镇', '2026-09-23', '2026-10-28',
       '2026-10-28', 1550.00,
       'SOLD', 'TZ26D102330', NULL, 0, 1, 3.00, 1550.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'zhouguifang';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D019', u.id, '红薯', '烟薯25', '江西省上饶市信州区沙溪镇', '2026-07-13', '2026-10-31',
       '2026-10-31', 800.00,
       'SOLD', 'TZ26D102467', NULL, 0, 1, 5.20, 800.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'farmer01';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D020', u.id, '北瓜', '北瓜一号', '江西省上饶市玉山县樟村镇', '2026-08-07', '2026-11-03',
       '2026-11-03', 950.00,
       'SOLD', 'TZ26D102604', NULL, 0, 1, 2.90, 950.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'farmer02';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D021', u.id, '黄瓜', '津优35号', '江西省上饶市弋阳县圭峰镇', '2026-09-02', '2026-11-06',
       '2026-11-06', 1100.00,
       'SOLD', 'TZ26D102741', NULL, 0, 1, 4.20, 1100.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'farmer03';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D022', u.id, '西红柿', '粉冠一号', '江西省上饶市铅山县汪二镇', '2026-08-06', '2026-11-09',
       '2026-11-09', 1250.00,
       'SOLD', 'TZ26D102878', NULL, 0, 1, 5.60, 1250.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'wangchunmei';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D023', u.id, '辣椒', '螺丝椒', '江西省上饶市婺源县紫阳镇', '2026-08-24', '2026-11-12',
       '2026-11-12', 1400.00,
       'SOLD', 'TZ26D103015', NULL, 0, 1, 6.80, 1400.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'chenzhiqiang';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D024', u.id, '茄子', '紫长茄', '江西省上饶市鄱阳县鄱阳镇', '2026-08-22', '2026-11-15',
       '2026-11-15', 1550.00,
       'SOLD', 'TZ26D103152', NULL, 0, 1, 4.80, 1550.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'liuhaitao';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D025', u.id, '南瓜', '南冠一号', '江西省上饶市广信区皂头镇', '2026-08-20', '2026-11-18',
       '2026-11-18', 800.00,
       'SOLD', 'TZ26D103289', NULL, 0, 1, 3.20, 800.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'zhouguifang';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D026', u.id, '玉米', '甜糯208', '江西省上饶市信州区沙溪镇', '2026-09-07', '2026-11-21',
       '2026-11-21', 950.00,
       'SOLD', 'TZ26D103426', NULL, 0, 1, 3.80, 950.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'farmer01';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D027', u.id, '豇豆', '之豇28-2', '江西省上饶市玉山县樟村镇', '2026-09-25', '2026-11-24',
       '2026-11-24', 1100.00,
       'SOLD', 'TZ26D103563', NULL, 0, 1, 7.50, 1100.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'farmer02';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D028', u.id, '小白菜', '上海青', '江西省上饶市弋阳县圭峰镇', '2026-10-23', '2026-11-27',
       '2026-11-27', 1250.00,
       'HARVESTED', 'TZ26D103700', NULL, 0, 1, 3.00, 1250.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'farmer03';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D029', u.id, '红薯', '烟薯25', '江西省上饶市铅山县汪二镇', '2026-08-12', '2026-11-30',
       '2026-11-30', 1400.00,
       'HARVESTED', 'TZ26D103837', NULL, 0, 1, 5.20, 1400.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'wangchunmei';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D030', u.id, '北瓜', '北瓜一号', '江西省上饶市婺源县紫阳镇', '2026-09-06', '2026-12-03',
       '2026-12-03', 1550.00,
       'HARVESTED', 'TZ26D103974', NULL, 0, 1, 2.90, 1550.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'chenzhiqiang';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D031', u.id, '黄瓜', '津优35号', '江西省上饶市鄱阳县鄱阳镇', '2026-10-02', '2026-12-06',
       '2026-12-06', 800.00,
       'HARVESTED', 'TZ26D104111', NULL, 0, 1, 4.20, 800.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'liuhaitao';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D032', u.id, '西红柿', '粉冠一号', '江西省上饶市广信区皂头镇', '2026-09-05', '2026-12-09',
       '2026-12-09', 950.00,
       'HARVESTED', 'TZ26D104248', NULL, 0, 1, 5.60, 950.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'zhouguifang';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D033', u.id, '辣椒', '螺丝椒', '江西省上饶市信州区沙溪镇', '2026-11-30', '2027-02-18',
       NULL, NULL,
       'PLANTING', NULL, NULL, 0, 1, 6.80, 1100.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'farmer01';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D034', u.id, '茄子', '紫长茄', '江西省上饶市玉山县樟村镇', '2026-11-23', '2027-02-16',
       NULL, NULL,
       'PLANTING', NULL, NULL, 0, 1, 4.80, 1250.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'farmer02';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D035', u.id, '南瓜', '南冠一号', '江西省上饶市弋阳县圭峰镇', '2026-11-16', '2027-02-14',
       NULL, NULL,
       'PLANTING', NULL, NULL, 0, 1, 3.20, 1400.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'farmer03';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D036', u.id, '玉米', '甜糯208', '江西省上饶市铅山县汪二镇', '2026-11-09', '2027-01-23',
       NULL, NULL,
       'PLANTING', NULL, NULL, 0, 1, 3.80, 1550.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'wangchunmei';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D037', u.id, '豇豆', '之豇28-2', '江西省上饶市婺源县紫阳镇', '2026-11-02', '2027-01-01',
       NULL, NULL,
       'PLANTING', NULL, NULL, 0, 1, 7.50, 800.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'chenzhiqiang';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D038', u.id, '小白菜', '上海青', '江西省上饶市鄱阳县鄱阳镇', '2026-10-26', '2026-11-30',
       '2026-11-30', 950.00,
       'HARVESTED', 'TZ26D105070', NULL, 0, 1, 3.00, 950.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'liuhaitao';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D039', u.id, '红薯', '烟薯25', '江西省上饶市广信区皂头镇', '2026-10-19', '2027-02-06',
       NULL, NULL,
       'PLANTING', NULL, NULL, 0, 1, 5.20, 1100.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'zhouguifang';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D040', u.id, '北瓜', '北瓜一号', '江西省上饶市信州区沙溪镇', '2026-10-12', '2027-01-08',
       NULL, NULL,
       'PLANTING', NULL, NULL, 0, 1, 2.90, 1250.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'farmer01';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D041', u.id, '黄瓜', '津优35号', '江西省上饶市玉山县樟村镇', '2026-10-05', '2026-12-09',
       '2026-12-09', 1400.00,
       'HARVESTED', 'TZ26D105481', NULL, 0, 1, 4.20, 1400.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'farmer02';
INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT 'BATCH2026D042', u.id, '西红柿', '粉冠一号', '江西省上饶市弋阳县圭峰镇', '2026-09-28', '2027-01-01',
       NULL, NULL,
       'PLANTING', NULL, NULL, 0, 1, 5.60, 1550.00, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = 'farmer03';

-- ---------- 4. 农事记录（每批 3~6 条，含 4 个违规打药样本） ----------
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-07-04', '种子', NULL, '整地后播种黄瓜，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D001';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-07-29', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D001';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-09-03', '苦参碱水剂（生物农药）', '30ml/桶', '发现蚜虫点片发生，临时补喷一次' FROM crop_batch WHERE batch_no = 'BATCH2026D001';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-08-13', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D001';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-08-28', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D001';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-09-07', NULL, NULL, '采收800斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D001';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-06-07', '种子', NULL, '整地后播种西红柿，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D002';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-07-02', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D002';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-08-23', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D002';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-07-17', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D002';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-08-01', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D002';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-09-10', NULL, NULL, '采收950斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D002';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-06-25', '种子', NULL, '整地后播种辣椒，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D003';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-07-20', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D003';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-08-26', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D003';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-08-04', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D003';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-08-19', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D003';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-09-13', NULL, NULL, '采收1100斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D003';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-06-23', '种子', NULL, '整地后播种茄子，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D004';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-07-18', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D004';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-08-29', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D004';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-08-02', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D004';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-08-17', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D004';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-09-16', NULL, NULL, '采收1250斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D004';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-06-21', '种子', NULL, '整地后播种南瓜，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D005';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-07-16', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D005';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-09-01', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D005';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-07-31', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D005';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-08-15', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D005';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-09-19', NULL, NULL, '采收1400斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D005';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-07-09', '种子', NULL, '整地后播种玉米，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D006';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-08-03', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D006';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-09-04', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D006';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-08-18', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D006';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-09-02', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D006';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-09-22', NULL, NULL, '采收1550斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D006';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-07-27', '种子', NULL, '整地后播种豇豆，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D007';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-08-21', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D007';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-09-07', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D007';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-09-05', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D007';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-09-25', NULL, NULL, '采收800斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D007';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-08-24', '种子', NULL, '整地后播种小白菜，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D008';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-09-18', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D008';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-09-10', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D008';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-10-03', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D008';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-09-28', NULL, NULL, '采收950斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D008';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-06-13', '种子', NULL, '整地后播种红薯，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D009';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-07-08', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D009';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-09-13', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D009';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-07-23', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D009';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-08-07', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D009';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-10-01', NULL, NULL, '采收1100斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D009';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-07-08', '种子', NULL, '整地后播种北瓜，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D010';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-08-02', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D010';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-09-16', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D010';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-08-17', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D010';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-09-01', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D010';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-10-04', NULL, NULL, '采收1250斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D010';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-08-03', '种子', NULL, '整地后播种黄瓜，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D011';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-08-28', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D011';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-09-19', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D011';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-09-12', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D011';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-09-27', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D011';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-10-07', NULL, NULL, '采收1400斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D011';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-07-07', '种子', NULL, '整地后播种西红柿，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D012';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-08-01', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D012';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-10-06', '苦参碱水剂（生物农药）', '30ml/桶', '发现蚜虫点片发生，临时补喷一次' FROM crop_batch WHERE batch_no = 'BATCH2026D012';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-08-16', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D012';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-08-31', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D012';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-10-10', NULL, NULL, '采收1550斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D012';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-07-25', '种子', NULL, '整地后播种辣椒，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D013';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-08-19', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D013';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-09-25', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D013';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-09-03', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D013';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-09-18', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D013';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-10-13', NULL, NULL, '采收800斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D013';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-07-23', '种子', NULL, '整地后播种茄子，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D014';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-08-17', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D014';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-09-28', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D014';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-09-01', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D014';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-09-16', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D014';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-10-16', NULL, NULL, '采收950斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D014';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-07-21', '种子', NULL, '整地后播种南瓜，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D015';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-08-15', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D015';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-10-01', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D015';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-08-30', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D015';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-09-14', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D015';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-10-19', NULL, NULL, '采收1100斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D015';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-08-08', '种子', NULL, '整地后播种玉米，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D016';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-09-02', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D016';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-10-04', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D016';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-09-17', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D016';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-10-02', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D016';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-10-22', NULL, NULL, '采收1250斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D016';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-08-26', '种子', NULL, '整地后播种豇豆，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D017';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-09-20', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D017';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-10-07', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D017';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-10-05', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D017';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-10-25', NULL, NULL, '采收1400斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D017';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-09-23', '种子', NULL, '整地后播种小白菜，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D018';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-10-18', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D018';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-10-10', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D018';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-11-02', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D018';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-10-28', NULL, NULL, '采收1550斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D018';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-07-13', '种子', NULL, '整地后播种红薯，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D019';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-08-07', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D019';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-10-13', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D019';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-08-22', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D019';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-09-06', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D019';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-10-31', NULL, NULL, '采收800斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D019';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-08-07', '种子', NULL, '整地后播种北瓜，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D020';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-09-01', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D020';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-10-16', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D020';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-09-16', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D020';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-10-01', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D020';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-11-03', NULL, NULL, '采收950斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D020';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-09-02', '种子', NULL, '整地后播种黄瓜，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D021';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-09-27', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D021';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-10-19', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D021';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-10-12', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D021';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-10-27', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D021';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-11-06', NULL, NULL, '采收1100斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D021';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-08-06', '种子', NULL, '整地后播种西红柿，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D022';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-08-31', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D022';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-10-22', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D022';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-09-15', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D022';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-09-30', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D022';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-11-09', NULL, NULL, '采收1250斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D022';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-08-24', '种子', NULL, '整地后播种辣椒，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D023';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-09-18', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D023';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-11-08', '苦参碱水剂（生物农药）', '30ml/桶', '发现蚜虫点片发生，临时补喷一次' FROM crop_batch WHERE batch_no = 'BATCH2026D023';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-10-03', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D023';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-10-18', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D023';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-11-12', NULL, NULL, '采收1400斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D023';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-08-22', '种子', NULL, '整地后播种茄子，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D024';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-09-16', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D024';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-10-28', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D024';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-10-01', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D024';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-10-16', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D024';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-11-15', NULL, NULL, '采收1550斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D024';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-08-20', '种子', NULL, '整地后播种南瓜，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D025';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-09-14', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D025';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-10-31', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D025';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-09-29', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D025';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-10-14', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D025';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-11-18', NULL, NULL, '采收800斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D025';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-09-07', '种子', NULL, '整地后播种玉米，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D026';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-10-02', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D026';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-11-03', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D026';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-10-17', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D026';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-11-01', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D026';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-11-21', NULL, NULL, '采收950斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D026';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-09-25', '种子', NULL, '整地后播种豇豆，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D027';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-10-20', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D027';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-11-06', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D027';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-11-04', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D027';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-11-24', NULL, NULL, '采收1100斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D027';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-10-23', '种子', NULL, '整地后播种小白菜，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D028';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-11-17', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D028';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-11-09', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D028';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-12-02', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D028';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-11-27', NULL, NULL, '采收1250斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D028';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-08-12', '种子', NULL, '整地后播种红薯，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D029';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-09-06', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D029';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-11-12', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D029';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-09-21', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D029';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-10-06', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D029';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-11-30', NULL, NULL, '采收1400斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D029';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-09-06', '种子', NULL, '整地后播种北瓜，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D030';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-10-01', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D030';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-11-15', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D030';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-10-16', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D030';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-10-31', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D030';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-12-03', NULL, NULL, '采收1550斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D030';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-10-02', '种子', NULL, '整地后播种黄瓜，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D031';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-10-27', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D031';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-11-18', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D031';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-11-11', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D031';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-11-26', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D031';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-12-06', NULL, NULL, '采收800斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D031';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-09-05', '种子', NULL, '整地后播种西红柿，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D032';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-09-30', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D032';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-11-21', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D032';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-10-15', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D032';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-10-30', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D032';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-12-09', NULL, NULL, '采收950斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D032';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-11-30', '种子', NULL, '整地后播种辣椒，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D033';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-11-23', '种子', NULL, '整地后播种茄子，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D034';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-11-16', '种子', NULL, '整地后播种南瓜，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D035';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-12-11', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D035';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-11-09', '种子', NULL, '整地后播种玉米，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D036';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-12-04', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D036';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-11-02', '种子', NULL, '整地后播种豇豆，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D037';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-11-27', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D037';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-12-12', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D037';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-10-26', '种子', NULL, '整地后播种小白菜，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D038';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-11-20', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D038';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-11-12', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D038';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-12-05', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D038';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-11-30', NULL, NULL, '采收950斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D038';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-10-19', '种子', NULL, '整地后播种红薯，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D039';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-11-13', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D039';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-11-28', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D039';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-10-12', '种子', NULL, '整地后播种北瓜，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D040';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-11-06', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D040';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-11-21', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D040';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-12-06', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D040';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-10-05', '种子', NULL, '整地后播种黄瓜，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D041';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-10-30', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D041';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'PESTICIDE', '2026-11-21', '苦参碱水剂（生物农药）', '20ml/桶', '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期' FROM crop_batch WHERE batch_no = 'BATCH2026D041';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-11-14', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D041';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-11-29', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D041';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'HARVEST', '2026-12-09', NULL, NULL, '采收1400斤，分拣装筐，当日送经销商' FROM crop_batch WHERE batch_no = 'BATCH2026D041';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'SOWING', '2026-09-28', '种子', NULL, '整地后播种西红柿，行距 40cm，播前用温水浸种' FROM crop_batch WHERE batch_no = 'BATCH2026D042';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'FERTILIZE', '2026-10-23', '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水' FROM crop_batch WHERE batch_no = 'BATCH2026D042';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-11-07', NULL, NULL, '滴灌 1.5 小时，田间持水量约 70%' FROM crop_batch WHERE batch_no = 'BATCH2026D042';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'WEED', '2026-11-22', NULL, NULL, '人工除草，未使用除草剂' FROM crop_batch WHERE batch_no = 'BATCH2026D042';
INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, 'IRRIGATE', '2026-12-07', NULL, NULL, '滴灌 1 小时，追施高钾水溶肥' FROM crop_batch WHERE batch_no = 'BATCH2026D042';

-- ---------- 5. 检测报告（已采收批次各 1~2 份，含 3 份不合格样本） ----------
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D001A', '江西省农产品质量安全检测中心', NULL, '2026-09-09', '不合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D001';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D001B', '谱尼测试集团（南昌）', NULL, '2026-09-13', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D001';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D002A', '上饶市食品药品检验检测中心', NULL, '2026-09-12', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D002';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D003A', '谱尼测试集团（南昌）', NULL, '2026-09-15', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D003';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D004A', '江西省农产品质量安全检测中心', NULL, '2026-09-18', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D004';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D005A', '上饶市食品药品检验检测中心', NULL, '2026-09-21', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D005';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D005B', '谱尼测试集团（南昌）', NULL, '2026-09-25', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D005';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D006A', '谱尼测试集团（南昌）', NULL, '2026-09-24', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D006';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D007A', '江西省农产品质量安全检测中心', NULL, '2026-09-27', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D007';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D008A', '上饶市食品药品检验检测中心', NULL, '2026-09-30', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D008';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D009A', '谱尼测试集团（南昌）', NULL, '2026-10-03', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D009';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D009B', '谱尼测试集团（南昌）', NULL, '2026-10-07', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D009';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D010A', '江西省农产品质量安全检测中心', NULL, '2026-10-06', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D010';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D011A', '上饶市食品药品检验检测中心', NULL, '2026-10-09', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D011';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D012A', '谱尼测试集团（南昌）', NULL, '2026-10-12', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D012';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D013A', '江西省农产品质量安全检测中心', NULL, '2026-10-15', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D013';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D013B', '谱尼测试集团（南昌）', NULL, '2026-10-19', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D013';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D014A', '上饶市食品药品检验检测中心', NULL, '2026-10-18', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D014';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D015A', '谱尼测试集团（南昌）', NULL, '2026-10-21', '不合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D015';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D016A', '江西省农产品质量安全检测中心', NULL, '2026-10-24', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D016';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D017A', '上饶市食品药品检验检测中心', NULL, '2026-10-27', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D017';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D017B', '谱尼测试集团（南昌）', NULL, '2026-10-31', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D017';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D018A', '谱尼测试集团（南昌）', NULL, '2026-10-30', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D018';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D019A', '江西省农产品质量安全检测中心', NULL, '2026-11-02', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D019';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D020A', '上饶市食品药品检验检测中心', NULL, '2026-11-05', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D020';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D021A', '谱尼测试集团（南昌）', NULL, '2026-11-08', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D021';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D021B', '谱尼测试集团（南昌）', NULL, '2026-11-12', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D021';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D022A', '江西省农产品质量安全检测中心', NULL, '2026-11-11', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D022';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D023A', '上饶市食品药品检验检测中心', NULL, '2026-11-14', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D023';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D024A', '谱尼测试集团（南昌）', NULL, '2026-11-17', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D024';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D025A', '江西省农产品质量安全检测中心', NULL, '2026-11-20', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D025';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D025B', '谱尼测试集团（南昌）', NULL, '2026-11-24', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D025';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D026A', '上饶市食品药品检验检测中心', NULL, '2026-11-23', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D026';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D027A', '谱尼测试集团（南昌）', NULL, '2026-11-26', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D027';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D028A', '江西省农产品质量安全检测中心', NULL, '2026-11-29', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D028';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D029A', '上饶市食品药品检验检测中心', NULL, '2026-12-02', '不合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D029';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D030A', '谱尼测试集团（南昌）', NULL, '2026-12-05', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D030';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D031A', '江西省农产品质量安全检测中心', NULL, '2026-12-08', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D031';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D032A', '上饶市食品药品检验检测中心', NULL, '2026-12-11', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D032';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D038A', '上饶市食品药品检验检测中心', NULL, '2026-12-02', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D038';
INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D041A', '上饶市食品药品检验检测中心', NULL, '2026-12-11', '合格'
FROM crop_batch WHERE batch_no = 'BATCH2026D041';

-- ---------- 6. 流转记录（采收 → 入库 → 出库，哈希列留空待补链） ----------
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 800.00, '江西省上饶市铅山县汪二镇', '2026-09-07 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'wangchunmei' WHERE b.batch_no = 'BATCH2026D001';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 800.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-09-08 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'wangchunmei'
JOIN sys_user d ON d.username = 'dealer01'
WHERE b.batch_no = 'BATCH2026D001';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 480.00, '上饶市农产品批发市场', '2026-09-11 06:40:00', '发往：南昌盒马鲜生（红谷滩店）'
FROM crop_batch b JOIN sys_user d ON d.username = 'dealer01' WHERE b.batch_no = 'BATCH2026D001';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 950.00, '江西省上饶市婺源县紫阳镇', '2026-09-10 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'chenzhiqiang' WHERE b.batch_no = 'BATCH2026D002';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 950.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-09-11 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'chenzhiqiang'
JOIN sys_user d ON d.username = 'dealer02'
WHERE b.batch_no = 'BATCH2026D002';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 570.00, '上饶市农产品批发市场', '2026-09-14 06:40:00', '发往：上饶步步高超市（万达店）'
FROM crop_batch b JOIN sys_user d ON d.username = 'dealer02' WHERE b.batch_no = 'BATCH2026D002';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 1100.00, '江西省上饶市鄱阳县鄱阳镇', '2026-09-13 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'liuhaitao' WHERE b.batch_no = 'BATCH2026D003';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 1100.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-09-14 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'liuhaitao'
JOIN sys_user d ON d.username = 'dealer03'
WHERE b.batch_no = 'BATCH2026D003';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 660.00, '上饶市农产品批发市场', '2026-09-17 06:40:00', '发往：杭州鲜丰水果批发行'
FROM crop_batch b JOIN sys_user d ON d.username = 'dealer03' WHERE b.batch_no = 'BATCH2026D003';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 1250.00, '江西省上饶市广信区皂头镇', '2026-09-16 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'zhouguifang' WHERE b.batch_no = 'BATCH2026D004';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 1250.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-09-17 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'zhouguifang'
JOIN sys_user d ON d.username = 'xiaotian'
WHERE b.batch_no = 'BATCH2026D004';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 750.00, '上饶市农产品批发市场', '2026-09-20 06:40:00', '发往：鹰潭永辉超市（月湖店）'
FROM crop_batch b JOIN sys_user d ON d.username = 'xiaotian' WHERE b.batch_no = 'BATCH2026D004';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 1400.00, '江西省上饶市信州区沙溪镇', '2026-09-19 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'farmer01' WHERE b.batch_no = 'BATCH2026D005';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 1400.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-09-20 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'farmer01'
JOIN sys_user d ON d.username = 'dealer01'
WHERE b.batch_no = 'BATCH2026D005';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 840.00, '上饶市农产品批发市场', '2026-09-23 06:40:00', '发往：南昌盒马鲜生（红谷滩店）'
FROM crop_batch b JOIN sys_user d ON d.username = 'dealer01' WHERE b.batch_no = 'BATCH2026D005';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 1550.00, '江西省上饶市玉山县樟村镇', '2026-09-22 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'farmer02' WHERE b.batch_no = 'BATCH2026D006';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 1550.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-09-23 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'farmer02'
JOIN sys_user d ON d.username = 'dealer02'
WHERE b.batch_no = 'BATCH2026D006';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 930.00, '上饶市农产品批发市场', '2026-09-26 06:40:00', '发往：上饶步步高超市（万达店）'
FROM crop_batch b JOIN sys_user d ON d.username = 'dealer02' WHERE b.batch_no = 'BATCH2026D006';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 800.00, '江西省上饶市弋阳县圭峰镇', '2026-09-25 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'farmer03' WHERE b.batch_no = 'BATCH2026D007';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 800.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-09-26 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'farmer03'
JOIN sys_user d ON d.username = 'dealer03'
WHERE b.batch_no = 'BATCH2026D007';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 480.00, '上饶市农产品批发市场', '2026-09-29 06:40:00', '发往：杭州鲜丰水果批发行'
FROM crop_batch b JOIN sys_user d ON d.username = 'dealer03' WHERE b.batch_no = 'BATCH2026D007';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 950.00, '江西省上饶市铅山县汪二镇', '2026-09-28 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'wangchunmei' WHERE b.batch_no = 'BATCH2026D008';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 950.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-09-29 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'wangchunmei'
JOIN sys_user d ON d.username = 'xiaotian'
WHERE b.batch_no = 'BATCH2026D008';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 570.00, '上饶市农产品批发市场', '2026-10-02 06:40:00', '发往：鹰潭永辉超市（月湖店）'
FROM crop_batch b JOIN sys_user d ON d.username = 'xiaotian' WHERE b.batch_no = 'BATCH2026D008';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 1100.00, '江西省上饶市婺源县紫阳镇', '2026-10-01 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'chenzhiqiang' WHERE b.batch_no = 'BATCH2026D009';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 1100.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-10-02 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'chenzhiqiang'
JOIN sys_user d ON d.username = 'dealer01'
WHERE b.batch_no = 'BATCH2026D009';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 660.00, '上饶市农产品批发市场', '2026-10-05 06:40:00', '发往：南昌盒马鲜生（红谷滩店）'
FROM crop_batch b JOIN sys_user d ON d.username = 'dealer01' WHERE b.batch_no = 'BATCH2026D009';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 1250.00, '江西省上饶市鄱阳县鄱阳镇', '2026-10-04 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'liuhaitao' WHERE b.batch_no = 'BATCH2026D010';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 1250.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-10-05 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'liuhaitao'
JOIN sys_user d ON d.username = 'dealer02'
WHERE b.batch_no = 'BATCH2026D010';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 750.00, '上饶市农产品批发市场', '2026-10-08 06:40:00', '发往：上饶步步高超市（万达店）'
FROM crop_batch b JOIN sys_user d ON d.username = 'dealer02' WHERE b.batch_no = 'BATCH2026D010';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 1400.00, '江西省上饶市广信区皂头镇', '2026-10-07 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'zhouguifang' WHERE b.batch_no = 'BATCH2026D011';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 1400.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-10-08 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'zhouguifang'
JOIN sys_user d ON d.username = 'dealer03'
WHERE b.batch_no = 'BATCH2026D011';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 840.00, '上饶市农产品批发市场', '2026-10-11 06:40:00', '发往：杭州鲜丰水果批发行'
FROM crop_batch b JOIN sys_user d ON d.username = 'dealer03' WHERE b.batch_no = 'BATCH2026D011';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 1550.00, '江西省上饶市信州区沙溪镇', '2026-10-10 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'farmer01' WHERE b.batch_no = 'BATCH2026D012';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 1550.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-10-11 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'farmer01'
JOIN sys_user d ON d.username = 'xiaotian'
WHERE b.batch_no = 'BATCH2026D012';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 930.00, '上饶市农产品批发市场', '2026-10-14 06:40:00', '发往：鹰潭永辉超市（月湖店）'
FROM crop_batch b JOIN sys_user d ON d.username = 'xiaotian' WHERE b.batch_no = 'BATCH2026D012';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 800.00, '江西省上饶市玉山县樟村镇', '2026-10-13 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'farmer02' WHERE b.batch_no = 'BATCH2026D013';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 800.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-10-14 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'farmer02'
JOIN sys_user d ON d.username = 'dealer01'
WHERE b.batch_no = 'BATCH2026D013';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 480.00, '上饶市农产品批发市场', '2026-10-17 06:40:00', '发往：南昌盒马鲜生（红谷滩店）'
FROM crop_batch b JOIN sys_user d ON d.username = 'dealer01' WHERE b.batch_no = 'BATCH2026D013';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 950.00, '江西省上饶市弋阳县圭峰镇', '2026-10-16 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'farmer03' WHERE b.batch_no = 'BATCH2026D014';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 950.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-10-17 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'farmer03'
JOIN sys_user d ON d.username = 'dealer02'
WHERE b.batch_no = 'BATCH2026D014';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 570.00, '上饶市农产品批发市场', '2026-10-20 06:40:00', '发往：上饶步步高超市（万达店）'
FROM crop_batch b JOIN sys_user d ON d.username = 'dealer02' WHERE b.batch_no = 'BATCH2026D014';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 1100.00, '江西省上饶市铅山县汪二镇', '2026-10-19 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'wangchunmei' WHERE b.batch_no = 'BATCH2026D015';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 1100.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-10-20 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'wangchunmei'
JOIN sys_user d ON d.username = 'dealer03'
WHERE b.batch_no = 'BATCH2026D015';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 660.00, '上饶市农产品批发市场', '2026-10-23 06:40:00', '发往：杭州鲜丰水果批发行'
FROM crop_batch b JOIN sys_user d ON d.username = 'dealer03' WHERE b.batch_no = 'BATCH2026D015';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 1250.00, '江西省上饶市婺源县紫阳镇', '2026-10-22 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'chenzhiqiang' WHERE b.batch_no = 'BATCH2026D016';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 1250.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-10-23 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'chenzhiqiang'
JOIN sys_user d ON d.username = 'xiaotian'
WHERE b.batch_no = 'BATCH2026D016';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 750.00, '上饶市农产品批发市场', '2026-10-26 06:40:00', '发往：鹰潭永辉超市（月湖店）'
FROM crop_batch b JOIN sys_user d ON d.username = 'xiaotian' WHERE b.batch_no = 'BATCH2026D016';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 1400.00, '江西省上饶市鄱阳县鄱阳镇', '2026-10-25 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'liuhaitao' WHERE b.batch_no = 'BATCH2026D017';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 1400.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-10-26 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'liuhaitao'
JOIN sys_user d ON d.username = 'dealer01'
WHERE b.batch_no = 'BATCH2026D017';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 840.00, '上饶市农产品批发市场', '2026-10-29 06:40:00', '发往：南昌盒马鲜生（红谷滩店）'
FROM crop_batch b JOIN sys_user d ON d.username = 'dealer01' WHERE b.batch_no = 'BATCH2026D017';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 1550.00, '江西省上饶市广信区皂头镇', '2026-10-28 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'zhouguifang' WHERE b.batch_no = 'BATCH2026D018';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 1550.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-10-29 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'zhouguifang'
JOIN sys_user d ON d.username = 'dealer02'
WHERE b.batch_no = 'BATCH2026D018';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 930.00, '上饶市农产品批发市场', '2026-11-01 06:40:00', '发往：上饶步步高超市（万达店）'
FROM crop_batch b JOIN sys_user d ON d.username = 'dealer02' WHERE b.batch_no = 'BATCH2026D018';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 800.00, '江西省上饶市信州区沙溪镇', '2026-10-31 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'farmer01' WHERE b.batch_no = 'BATCH2026D019';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 800.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-11-01 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'farmer01'
JOIN sys_user d ON d.username = 'dealer03'
WHERE b.batch_no = 'BATCH2026D019';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 480.00, '上饶市农产品批发市场', '2026-11-04 06:40:00', '发往：杭州鲜丰水果批发行'
FROM crop_batch b JOIN sys_user d ON d.username = 'dealer03' WHERE b.batch_no = 'BATCH2026D019';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 950.00, '江西省上饶市玉山县樟村镇', '2026-11-03 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'farmer02' WHERE b.batch_no = 'BATCH2026D020';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 950.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-11-04 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'farmer02'
JOIN sys_user d ON d.username = 'xiaotian'
WHERE b.batch_no = 'BATCH2026D020';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 570.00, '上饶市农产品批发市场', '2026-11-07 06:40:00', '发往：鹰潭永辉超市（月湖店）'
FROM crop_batch b JOIN sys_user d ON d.username = 'xiaotian' WHERE b.batch_no = 'BATCH2026D020';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 1100.00, '江西省上饶市弋阳县圭峰镇', '2026-11-06 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'farmer03' WHERE b.batch_no = 'BATCH2026D021';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 1100.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-11-07 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'farmer03'
JOIN sys_user d ON d.username = 'dealer01'
WHERE b.batch_no = 'BATCH2026D021';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 660.00, '上饶市农产品批发市场', '2026-11-10 06:40:00', '发往：南昌盒马鲜生（红谷滩店）'
FROM crop_batch b JOIN sys_user d ON d.username = 'dealer01' WHERE b.batch_no = 'BATCH2026D021';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 1250.00, '江西省上饶市铅山县汪二镇', '2026-11-09 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'wangchunmei' WHERE b.batch_no = 'BATCH2026D022';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 1250.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-11-10 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'wangchunmei'
JOIN sys_user d ON d.username = 'dealer02'
WHERE b.batch_no = 'BATCH2026D022';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 750.00, '上饶市农产品批发市场', '2026-11-13 06:40:00', '发往：上饶步步高超市（万达店）'
FROM crop_batch b JOIN sys_user d ON d.username = 'dealer02' WHERE b.batch_no = 'BATCH2026D022';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 1400.00, '江西省上饶市婺源县紫阳镇', '2026-11-12 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'chenzhiqiang' WHERE b.batch_no = 'BATCH2026D023';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 1400.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-11-13 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'chenzhiqiang'
JOIN sys_user d ON d.username = 'dealer03'
WHERE b.batch_no = 'BATCH2026D023';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 840.00, '上饶市农产品批发市场', '2026-11-16 06:40:00', '发往：杭州鲜丰水果批发行'
FROM crop_batch b JOIN sys_user d ON d.username = 'dealer03' WHERE b.batch_no = 'BATCH2026D023';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 1550.00, '江西省上饶市鄱阳县鄱阳镇', '2026-11-15 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'liuhaitao' WHERE b.batch_no = 'BATCH2026D024';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 1550.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-11-16 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'liuhaitao'
JOIN sys_user d ON d.username = 'xiaotian'
WHERE b.batch_no = 'BATCH2026D024';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 930.00, '上饶市农产品批发市场', '2026-11-19 06:40:00', '发往：鹰潭永辉超市（月湖店）'
FROM crop_batch b JOIN sys_user d ON d.username = 'xiaotian' WHERE b.batch_no = 'BATCH2026D024';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 800.00, '江西省上饶市广信区皂头镇', '2026-11-18 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'zhouguifang' WHERE b.batch_no = 'BATCH2026D025';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 800.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-11-19 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'zhouguifang'
JOIN sys_user d ON d.username = 'dealer01'
WHERE b.batch_no = 'BATCH2026D025';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 480.00, '上饶市农产品批发市场', '2026-11-22 06:40:00', '发往：南昌盒马鲜生（红谷滩店）'
FROM crop_batch b JOIN sys_user d ON d.username = 'dealer01' WHERE b.batch_no = 'BATCH2026D025';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 950.00, '江西省上饶市信州区沙溪镇', '2026-11-21 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'farmer01' WHERE b.batch_no = 'BATCH2026D026';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 950.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-11-22 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'farmer01'
JOIN sys_user d ON d.username = 'dealer02'
WHERE b.batch_no = 'BATCH2026D026';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 570.00, '上饶市农产品批发市场', '2026-11-25 06:40:00', '发往：上饶步步高超市（万达店）'
FROM crop_batch b JOIN sys_user d ON d.username = 'dealer02' WHERE b.batch_no = 'BATCH2026D026';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 1100.00, '江西省上饶市玉山县樟村镇', '2026-11-24 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'farmer02' WHERE b.batch_no = 'BATCH2026D027';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 1100.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-11-25 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'farmer02'
JOIN sys_user d ON d.username = 'dealer03'
WHERE b.batch_no = 'BATCH2026D027';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', 660.00, '上饶市农产品批发市场', '2026-11-28 06:40:00', '发往：杭州鲜丰水果批发行'
FROM crop_batch b JOIN sys_user d ON d.username = 'dealer03' WHERE b.batch_no = 'BATCH2026D027';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 1250.00, '江西省上饶市弋阳县圭峰镇', '2026-11-27 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'farmer03' WHERE b.batch_no = 'BATCH2026D028';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 1250.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-11-28 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'farmer03'
JOIN sys_user d ON d.username = 'xiaotian'
WHERE b.batch_no = 'BATCH2026D028';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 1400.00, '江西省上饶市铅山县汪二镇', '2026-11-30 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'wangchunmei' WHERE b.batch_no = 'BATCH2026D029';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 1400.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-12-01 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'wangchunmei'
JOIN sys_user d ON d.username = 'dealer01'
WHERE b.batch_no = 'BATCH2026D029';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 1550.00, '江西省上饶市婺源县紫阳镇', '2026-12-03 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'chenzhiqiang' WHERE b.batch_no = 'BATCH2026D030';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 1550.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-12-04 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'chenzhiqiang'
JOIN sys_user d ON d.username = 'dealer02'
WHERE b.batch_no = 'BATCH2026D030';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 800.00, '江西省上饶市鄱阳县鄱阳镇', '2026-12-06 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'liuhaitao' WHERE b.batch_no = 'BATCH2026D031';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 800.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-12-07 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'liuhaitao'
JOIN sys_user d ON d.username = 'dealer03'
WHERE b.batch_no = 'BATCH2026D031';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 950.00, '江西省上饶市广信区皂头镇', '2026-12-09 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'zhouguifang' WHERE b.batch_no = 'BATCH2026D032';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 950.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-12-10 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'zhouguifang'
JOIN sys_user d ON d.username = 'xiaotian'
WHERE b.batch_no = 'BATCH2026D032';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 950.00, '江西省上饶市鄱阳县鄱阳镇', '2026-11-30 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'liuhaitao' WHERE b.batch_no = 'BATCH2026D038';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 950.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-12-01 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'liuhaitao'
JOIN sys_user d ON d.username = 'dealer02'
WHERE b.batch_no = 'BATCH2026D038';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', 1400.00, '江西省上饶市玉山县樟村镇', '2026-12-09 08:30:00', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = 'farmer02' WHERE b.batch_no = 'BATCH2026D041';
INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', 1400.00, COALESCE(d.address, '上饶市农产品批发市场'), '2026-12-10 09:10:00', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = 'farmer02'
JOIN sys_user d ON d.username = 'dealer01'
WHERE b.batch_no = 'BATCH2026D041';

-- ---------- 7. 扫码日志（近 14 天，供大屏趋势与热力） ----------
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.0.143', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-29 08:00:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D032';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.7.143', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-29 11:13:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D001';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.14.143', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-29 14:26:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D004';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.21.143', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-29 17:39:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D007';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.28.143', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-29 20:52:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D010';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.35.143', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-29 10:05:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D013';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.42.143', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-29 13:18:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D016';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.49.143', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-29 16:31:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D019';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.56.143', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-29 19:44:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D022';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.63.143', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-29 09:57:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D025';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.70.143', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-29 12:10:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D028';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.77.143', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-29 15:23:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D031';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.84.143', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-29 18:36:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D041';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.91.143', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-29 08:49:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D003';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.98.143', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-29 11:02:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D006';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.105.143', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-29 14:15:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D009';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.112.143', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-29 17:28:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D012';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.119.143', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-29 20:41:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D015';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.126.143', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-29 10:54:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D018';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.133.143', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-29 13:07:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D021';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.140.143', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-29 16:20:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D024';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.0.132', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-30 08:00:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D027';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.7.132', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-30 11:13:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D030';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.14.132', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-30 14:26:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D038';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.21.132', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-30 17:39:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D002';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.28.132', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-30 20:52:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D005';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.35.132', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-30 10:05:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D008';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.42.132', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-30 13:18:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D011';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.49.132', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-30 16:31:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D014';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.56.132', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-30 19:44:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D017';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.63.132', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-30 09:57:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D020';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.70.132', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-30 12:10:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D023';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.77.132', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-30 15:23:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D026';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.84.132', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-30 18:36:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D029';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.91.132', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-11-30 08:49:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D032';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.0.121', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-01 08:00:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D022';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.7.121', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-01 11:13:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D025';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.14.121', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-01 14:26:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D028';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.21.121', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-01 17:39:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D031';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.28.121', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-01 20:52:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D041';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.35.121', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-01 10:05:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D003';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.42.121', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-01 13:18:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D006';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.0.110', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-02 08:00:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D017';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.7.110', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-02 11:13:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D020';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.14.110', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-02 14:26:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D023';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.21.110', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-02 17:39:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D026';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.28.110', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-02 20:52:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D029';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.35.110', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-02 10:05:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D032';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.42.110', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-02 13:18:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D001';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.49.110', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-02 16:31:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D004';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.56.110', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-02 19:44:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D007';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.63.110', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-02 09:57:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D010';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.70.110', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-02 12:10:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D013';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.77.110', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-02 15:23:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D016';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.84.110', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-02 18:36:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D019';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.91.110', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-02 08:49:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D022';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.98.110', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-02 11:02:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D025';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.105.110', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-02 14:15:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D028';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.112.110', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-02 17:28:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D031';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.119.110', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-02 20:41:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D041';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.126.110', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-02 10:54:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D003';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.0.99', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-03 08:00:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D012';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.7.99', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-03 11:13:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D015';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.14.99', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-03 14:26:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D018';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.21.99', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-03 17:39:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D021';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.28.99', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-03 20:52:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D024';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.35.99', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-03 10:05:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D027';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.42.99', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-03 13:18:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D030';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.49.99', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-03 16:31:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D038';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.56.99', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-03 19:44:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D002';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.63.99', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-03 09:57:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D005';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.70.99', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-03 12:10:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D008';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.77.99', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-03 15:23:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D011';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.0.88', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-04 08:00:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D007';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.7.88', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-04 11:13:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D010';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.14.88', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-04 14:26:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D013';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.21.88', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-04 17:39:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D016';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.28.88', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-04 20:52:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D019';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.35.88', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-04 10:05:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D022';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.42.88', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-04 13:18:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D025';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.49.88', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-04 16:31:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D028';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.56.88', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-04 19:44:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D031';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.63.88', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-04 09:57:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D041';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.70.88', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-04 12:10:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D003';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.77.88', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-04 15:23:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D006';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.84.88', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-04 18:36:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D009';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.91.88', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-04 08:49:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D012';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.98.88', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-04 11:02:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D015';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.105.88', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-04 14:15:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D018';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.112.88', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-04 17:28:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D021';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.119.88', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-04 20:41:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D024';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.126.88', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-04 10:54:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D027';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.133.88', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-04 13:07:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D030';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.140.88', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-04 16:20:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D038';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.147.88', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-04 19:33:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D002';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.154.88', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-04 09:46:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D005';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.161.88', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-04 12:59:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D008';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.0.77', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-05 08:00:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D002';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.7.77', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-05 11:13:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D005';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.14.77', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-05 14:26:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D008';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.21.77', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-05 17:39:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D011';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.28.77', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-05 20:52:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D014';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.35.77', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-05 10:05:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D017';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.42.77', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-05 13:18:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D020';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.49.77', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-05 16:31:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D023';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.56.77', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-05 19:44:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D026';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.63.77', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-05 09:57:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D029';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.70.77', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-05 12:10:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D032';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.77.77', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-05 15:23:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D001';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.84.77', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-05 18:36:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D004';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.91.77', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-05 08:49:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D007';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.98.77', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-05 11:02:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D010';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.105.77', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-05 14:15:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D013';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.112.77', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-05 17:28:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D016';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.0.66', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-06 08:00:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D031';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.7.66', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-06 11:13:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D041';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.14.66', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-06 14:26:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D003';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.21.66', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-06 17:39:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D006';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.28.66', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-06 20:52:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D009';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.35.66', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-06 10:05:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D012';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.42.66', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-06 13:18:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D015';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.49.66', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-06 16:31:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D018';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.56.66', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-06 19:44:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D021';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.63.66', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-06 09:57:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D024';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.0.55', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-07 08:00:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D026';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.7.55', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-07 11:13:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D029';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.14.55', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-07 14:26:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D032';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.21.55', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-07 17:39:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D001';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.28.55', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-07 20:52:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D004';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.35.55', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-07 10:05:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D007';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.42.55', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-07 13:18:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D010';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.49.55', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-07 16:31:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D013';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.56.55', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-07 19:44:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D016';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.63.55', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-07 09:57:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D019';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.70.55', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-07 12:10:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D022';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.77.55', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-07 15:23:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D025';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.84.55', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-07 18:36:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D028';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.91.55', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-07 08:49:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D031';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.98.55', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-07 11:02:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D041';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.105.55', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-07 14:15:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D003';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.112.55', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-07 17:28:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D006';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.119.55', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-07 20:41:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D009';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.126.55', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-07 10:54:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D012';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.133.55', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-07 13:07:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D015';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.140.55', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-07 16:20:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D018';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.147.55', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-07 19:33:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D021';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.0.44', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-08 08:00:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D021';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.7.44', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-08 11:13:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D024';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.14.44', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-08 14:26:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D027';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.21.44', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-08 17:39:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D030';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.28.44', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-08 20:52:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D038';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.35.44', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-08 10:05:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D002';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.42.44', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-08 13:18:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D005';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.49.44', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-08 16:31:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D008';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.56.44', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-08 19:44:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D011';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.63.44', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-08 09:57:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D014';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.70.44', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-08 12:10:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D017';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.77.44', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-08 15:23:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D020';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.84.44', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-08 18:36:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D023';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.91.44', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-08 08:49:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D026';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.98.44', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-08 11:02:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D029';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.0.33', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-09 08:00:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D016';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.7.33', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-09 11:13:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D019';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.14.33', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-09 14:26:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D022';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.21.33', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-09 17:39:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D025';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.28.33', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-09 20:52:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D028';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.35.33', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-09 10:05:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D031';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.42.33', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-09 13:18:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D041';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.49.33', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-09 16:31:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D003';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.0.22', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-10 08:00:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D011';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.7.22', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-10 11:13:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D014';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.14.22', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-10 14:26:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D017';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.21.22', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-10 17:39:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D020';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.28.22', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-10 20:52:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D023';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.35.22', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-10 10:05:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D026';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.42.22', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-10 13:18:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D029';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.49.22', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-10 16:31:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D032';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.56.22', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-10 19:44:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D001';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.63.22', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-10 09:57:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D004';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.70.22', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-10 12:10:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D007';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.77.22', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-10 15:23:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D010';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.84.22', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-10 18:36:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D013';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.91.22', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-10 08:49:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D016';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.98.22', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-10 11:02:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D019';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.105.22', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-10 14:15:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D022';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.112.22', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-10 17:28:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D025';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.119.22', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-10 20:41:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D028';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.126.22', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-10 10:54:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D031';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.133.22', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-10 13:07:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D041';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.0.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-11 08:00:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D006';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.7.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-11 11:13:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D009';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.14.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-11 14:26:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D012';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.21.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-11 17:39:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D015';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.28.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-11 20:52:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D018';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.35.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-11 10:05:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D021';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.42.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-11 13:18:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D024';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.49.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-11 16:31:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D027';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.56.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-11 19:44:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D030';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.63.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-11 09:57:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D038';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.70.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-11 12:10:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D002';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.77.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-11 15:23:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D005';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.84.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-11 18:36:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D008';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.0.0', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-12 08:00:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D001';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.7.0', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-12 11:13:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D004';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.14.0', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-12 14:26:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D007';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.21.0', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-12 17:39:00', 'PACKAGE'
FROM crop_batch WHERE batch_no = 'BATCH2026D010';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.28.0', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-12 20:52:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D013';
INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.35.0', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '2026-12-12 10:05:00', 'LINK'
FROM crop_batch WHERE batch_no = 'BATCH2026D016';

-- ---------- 8. 投诉工单（14 条：已关闭 / 处理中 / 待处理含超时） ----------
INSERT INTO complaint (batch_id, complainant, phone, query_code, type, content, images, status, reply, create_time, reply_time, sla_hours, first_reply_time, overdue)
SELECT id, '刘女士', '13806000000', 'QC26D00000000001',
       'QUALITY', '黄瓜到家第二天就发软流水，怀疑不是当天采收的。', NULL, 'CLOSED', '已核实为运输环节挤压导致，已按订单全额退款并加强装箱缓冲，感谢反馈。',
       '2026-11-16 10:05:00', '2026-11-17 15:20:00',
       24, '2026-11-16 11:40:00', 0
FROM crop_batch WHERE batch_no = 'BATCH2026D001';
INSERT INTO complaint (batch_id, complainant, phone, query_code, type, content, images, status, reply, create_time, reply_time, sla_hours, first_reply_time, overdue)
SELECT id, '王先生', '13806000137', 'QC26D00000000002',
       'WEIGHT', '标注 5 斤净重，实际称重只有 4.3 斤。', NULL, 'CLOSED', '复查分拣称重记录，确认为称重误差 0.3 斤，已补发差额并校准电子秤。',
       '2026-11-20 10:05:00', '2026-11-21 15:20:00',
       24, '2026-11-20 11:40:00', 0
FROM crop_batch WHERE batch_no = 'BATCH2026D005';
INSERT INTO complaint (batch_id, complainant, phone, query_code, type, content, images, status, reply, create_time, reply_time, sla_hours, first_reply_time, overdue)
SELECT id, '陈同学', '13806000274', 'QC26D00000000003',
       'FAKE', '扫出来的产地和包装箱上印的不一致，希望核实。', NULL, 'CLOSED', '经核对为本批次换包装后未同步标签，已更正并在系统内重新绑定溯源码。',
       '2026-11-23 10:05:00', '2026-11-24 15:20:00',
       24, '2026-11-23 11:40:00', 0
FROM crop_batch WHERE batch_no = 'BATCH2026D009';
INSERT INTO complaint (batch_id, complainant, phone, query_code, type, content, images, status, reply, create_time, reply_time, sla_hours, first_reply_time, overdue)
SELECT id, '黄女士', '13806000411', 'QC26D00000000004',
       'QUALITY', '西红柿有个别腐烂，希望加强分拣。', NULL, 'CLOSED', '已核实为运输环节挤压导致，已按订单全额退款并加强装箱缓冲，感谢反馈。',
       '2026-11-27 10:05:00', '2026-11-28 15:20:00',
       24, '2026-11-27 11:40:00', 0
FROM crop_batch WHERE batch_no = 'BATCH2026D013';
INSERT INTO complaint (batch_id, complainant, phone, query_code, type, content, images, status, reply, create_time, reply_time, sla_hours, first_reply_time, overdue)
SELECT id, '周先生', '13806000548', 'QC26D00000000005',
       'OTHER', '想问一下这批辣椒是不是大棚种植的？', NULL, 'CLOSED', '已记录建议，将在下个版本中加入采收提醒功能。',
       '2026-12-01 10:05:00', '2026-12-02 15:20:00',
       48, '2026-12-01 11:40:00', 0
FROM crop_batch WHERE batch_no = 'BATCH2026D017';
INSERT INTO complaint (batch_id, complainant, phone, query_code, type, content, images, status, reply, create_time, reply_time, sla_hours, first_reply_time, overdue)
SELECT id, '吴女士', '13806000685', 'QC26D00000000006',
       'WEIGHT', '两箱重量差得比较多，麻烦看一下称重记录。', NULL, 'CLOSED', '复查分拣称重记录，确认为称重误差 0.3 斤，已补发差额并校准电子秤。',
       '2026-12-03 10:05:00', '2026-12-04 15:20:00',
       24, '2026-12-03 11:40:00', 0
FROM crop_batch WHERE batch_no = 'BATCH2026D021';
INSERT INTO complaint (batch_id, complainant, phone, query_code, type, content, images, status, reply, create_time, reply_time, sla_hours, first_reply_time, overdue)
SELECT id, '刘女士', '13806000822', 'QC26D00000000007',
       'QUALITY', '红薯表皮有黑斑，不确定是否影响食用。', NULL, 'PROCESSING', '已核实为运输环节挤压导致，已按订单全额退款并加强装箱缓冲，感谢反馈。',
       '2026-12-07 10:05:00', '2026-12-08 15:20:00',
       24, '2026-12-07 11:40:00', 0
FROM crop_batch WHERE batch_no = 'BATCH2026D025';
INSERT INTO complaint (batch_id, complainant, phone, query_code, type, content, images, status, reply, create_time, reply_time, sla_hours, first_reply_time, overdue)
SELECT id, '王先生', '13806000959', 'QC26D00000000008',
       'FAKE', '溯源页显示检测合格，但包装上没有检测报告编号。', NULL, 'PROCESSING', '经核对为本批次换包装后未同步标签，已更正并在系统内重新绑定溯源码。',
       '2026-12-08 10:05:00', '2026-12-09 15:20:00',
       24, '2026-12-08 11:40:00', 0
FROM crop_batch WHERE batch_no = 'BATCH2026D029';
INSERT INTO complaint (batch_id, complainant, phone, query_code, type, content, images, status, reply, create_time, reply_time, sla_hours, first_reply_time, overdue)
SELECT id, '陈同学', '13806001096', 'QC26D00000000009',
       'WEIGHT', '感觉比上次买的轻，能提供分拣称重照片吗？', NULL, 'PROCESSING', '复查分拣称重记录，确认为称重误差 0.3 斤，已补发差额并校准电子秤。',
       '2026-12-09 10:05:00', '2026-12-10 15:20:00',
       48, '2026-12-09 11:40:00', 0
FROM crop_batch WHERE batch_no = 'BATCH2026D038';
INSERT INTO complaint (batch_id, complainant, phone, query_code, type, content, images, status, reply, create_time, reply_time, sla_hours, first_reply_time, overdue)
SELECT id, '黄女士', '13806001233', 'QC26D00000000010',
       'OTHER', '希望增加采收日期的短信提醒。', NULL, 'PROCESSING', '已记录建议，将在下个版本中加入采收提醒功能。',
       '2026-12-10 10:05:00', '2026-12-11 15:20:00',
       48, '2026-12-10 11:40:00', 0
FROM crop_batch WHERE batch_no = 'BATCH2026D003';
INSERT INTO complaint (batch_id, complainant, phone, query_code, type, content, images, status, reply, create_time, reply_time, sla_hours, first_reply_time, overdue)
SELECT id, '周先生', '13806001370', 'QC26D00000000011',
       'QUALITY', '玉米煮后有异味，已拍照留存。', NULL, 'PENDING', NULL,
       '2026-12-09 10:05:00', NULL,
       24, NULL, 1
FROM crop_batch WHERE batch_no = 'BATCH2026D007';
INSERT INTO complaint (batch_id, complainant, phone, query_code, type, content, images, status, reply, create_time, reply_time, sla_hours, first_reply_time, overdue)
SELECT id, '吴女士', '13806001507', 'QC26D00000000012',
       'FAKE', '同一个溯源码扫出来两个不同批次，怀疑重复使用。', NULL, 'PENDING', NULL,
       '2026-12-10 10:05:00', NULL,
       24, NULL, 1
FROM crop_batch WHERE batch_no = 'BATCH2026D011';
INSERT INTO complaint (batch_id, complainant, phone, query_code, type, content, images, status, reply, create_time, reply_time, sla_hours, first_reply_time, overdue)
SELECT id, '刘女士', '13806001644', 'QC26D00000000013',
       'WEIGHT', '散装称重与标签不一致，请给出解释。', NULL, 'PENDING', NULL,
       '2026-12-11 10:05:00', NULL,
       24, NULL, 0
FROM crop_batch WHERE batch_no = 'BATCH2026D015';
INSERT INTO complaint (batch_id, complainant, phone, query_code, type, content, images, status, reply, create_time, reply_time, sla_hours, first_reply_time, overdue)
SELECT id, '王先生', '13806001781', 'QC26D00000000014',
       'OTHER', '能不能按周配送？现在一次买太多吃不完。', NULL, 'PENDING', NULL,
       '2026-12-12 10:05:00', NULL,
       48, NULL, 0
FROM crop_batch WHERE batch_no = 'BATCH2026D019';

-- 完成：42 批演示数据写入，可在管理端为各批次执行“补链”后演示哈希链校验
