-- =============================================
-- 农产品全链路溯源管理平台 - 数据库建表脚本
-- 数据库：nongyeplus
-- 说明：
--   1. 本文件于 2026-12-15 由线上演示库结构导出，共 14 张表：
--      基础业务 7 张（用户、批次、农事、流转、报告、投诉、扫码）
--      + 信任与消费侧 7 张（承诺、履约、知识库、消费者账号/事件/关注/订阅）
--   2. sys_user 密码为 BCrypt；应用启动时 PasswordMigrationRunner 会迁移历史 MD5 数据
--   3. sys_user / crop_batch 支持软删除（deleted 字段），应用层查询需过滤 deleted=0
--   4. 建表后导入 sql/seed_demo.sql 即为与线上一致的完整演示库
-- =============================================

CREATE DATABASE IF NOT EXISTS nongyeplus DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE nongyeplus;
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS `complaint`;

CREATE TABLE `complaint` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `batch_id` bigint DEFAULT NULL COMMENT '关联批次',
  `complainant` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '投诉人',
  `phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '联系电话',
  `query_code` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '消费者查询/确认凭证',
  `type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '投诉类型',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '投诉内容',
  `images` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '凭证图片（逗号分隔）',
  `status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT 'PENDING' COMMENT 'PENDING待处理/PROCESSING处理中/CLOSED已关闭',
  `reply` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '处理回复',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `reply_time` datetime DEFAULT NULL,
  `consumer_reply` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '消费者确认回复',
  `consumer_reply_time` datetime DEFAULT NULL COMMENT '消费者确认时间',
  `consumer_id` bigint DEFAULT NULL,
  `sla_hours` int DEFAULT '24',
  `first_reply_time` datetime DEFAULT NULL,
  `overdue` tinyint DEFAULT '0',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `uk_complaint_query_code` (`query_code`) USING BTREE,
  KEY `idx_complaint_batch` (`batch_id`) USING BTREE,
  KEY `idx_complaint_status` (`status`) USING BTREE,
  CONSTRAINT `fk_complaint_batch` FOREIGN KEY (`batch_id`) REFERENCES `crop_batch` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ROW_FORMAT=DYNAMIC COMMENT='投诉表';

DROP TABLE IF EXISTS `consumer_account`;

CREATE TABLE `consumer_account` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `nickname` varchar(50) DEFAULT NULL,
  `phone` varchar(20) NOT NULL,
  `open_id` varchar(64) DEFAULT NULL,
  `trust_level` varchar(20) DEFAULT 'FOLLOWER',
  `invite_code` varchar(32) DEFAULT NULL,
  `inviter_type` varchar(20) DEFAULT NULL,
  `inviter_id` bigint DEFAULT NULL,
  `profile_json` varchar(1000) DEFAULT NULL,
  `status` tinyint DEFAULT '1',
  `last_active_time` datetime DEFAULT NULL,
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_consumer_phone` (`phone`),
  KEY `idx_consumer_inviter` (`inviter_type`,`inviter_id`)
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='信任者账户表';

DROP TABLE IF EXISTS `consumer_event`;

CREATE TABLE `consumer_event` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `consumer_id` bigint DEFAULT NULL,
  `event_type` varchar(30) DEFAULT NULL,
  `batch_id` bigint DEFAULT NULL,
  `payload` varchar(1000) DEFAULT NULL,
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_event_consumer` (`consumer_id`,`create_time`),
  KEY `idx_event_type` (`event_type`,`create_time`)
) ENGINE=InnoDB AUTO_INCREMENT=53 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='消费者行为事件表';

DROP TABLE IF EXISTS `consumer_follow`;

CREATE TABLE `consumer_follow` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `consumer_id` bigint NOT NULL,
  `target_type` varchar(20) NOT NULL,
  `target_id` bigint NOT NULL,
  `notify_enabled` tinyint DEFAULT '1',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_follow` (`consumer_id`,`target_type`,`target_id`),
  KEY `idx_follow_target` (`target_type`,`target_id`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='关注关系表';

DROP TABLE IF EXISTS `consumer_subscription`;

CREATE TABLE `consumer_subscription` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `consumer_id` bigint NOT NULL,
  `batch_id` bigint DEFAULT NULL,
  `crop_name` varchar(50) NOT NULL,
  `qty` decimal(10,2) DEFAULT NULL,
  `unit` varchar(10) DEFAULT '斤',
  `cycle_days` int DEFAULT '7',
  `next_date` date DEFAULT NULL,
  `status` varchar(20) DEFAULT 'ACTIVE',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_sub_consumer` (`consumer_id`,`status`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='常购订阅表';

DROP TABLE IF EXISTS `crop_batch`;

CREATE TABLE `crop_batch` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `batch_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '批次编号',
  `farmer_id` bigint NOT NULL COMMENT '所属农户ID',
  `crop_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '作物名称',
  `variety` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '品种',
  `land_location` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '产地/地块位置',
  `plant_date` date DEFAULT NULL COMMENT '播种日期',
  `expect_harvest_date` date DEFAULT NULL COMMENT '预计采收日期',
  `actual_harvest_date` date DEFAULT NULL COMMENT '实际采收日期',
  `harvest_weight` decimal(10,2) DEFAULT NULL COMMENT '采收重量（斤）',
  `status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT 'PLANTING' COMMENT 'PLANTING种植中/HARVESTED已采收/SOLD已售罄',
  `trace_code` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '溯源码',
  `qr_code_path` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '二维码图片路径',
  `deleted` tinyint DEFAULT '0' COMMENT '软删除：0正常 1已删除',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `on_sale` tinyint DEFAULT '0',
  `price` decimal(10,2) DEFAULT NULL,
  `stock` decimal(10,2) DEFAULT NULL,
  `subscribe_open` tinyint DEFAULT '0',
  `promise_summary` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `batch_no` (`batch_no`) USING BTREE,
  KEY `idx_crop_batch_farmer` (`farmer_id`) USING BTREE,
  KEY `idx_crop_batch_status` (`status`) USING BTREE,
  KEY `idx_crop_batch_trace` (`trace_code`) USING BTREE,
  KEY `idx_crop_batch_crop` (`crop_name`) USING BTREE,
  CONSTRAINT `fk_crop_batch_farmer` FOREIGN KEY (`farmer_id`) REFERENCES `sys_user` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=48 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ROW_FORMAT=DYNAMIC COMMENT='种植批次表';

DROP TABLE IF EXISTS `detection_report`;

CREATE TABLE `detection_report` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `batch_id` bigint NOT NULL,
  `report_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '报告编号',
  `institution` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '检测机构',
  `report_url` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '报告文件路径',
  `report_date` date DEFAULT NULL COMMENT '检测日期',
  `result` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '合格/不合格',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  KEY `idx_detection_report_batch` (`batch_id`) USING BTREE,
  CONSTRAINT `fk_detection_report_batch` FOREIGN KEY (`batch_id`) REFERENCES `crop_batch` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=45 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ROW_FORMAT=DYNAMIC COMMENT='检测报告表';

DROP TABLE IF EXISTS `farming_log`;

CREATE TABLE `farming_log` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `batch_id` bigint NOT NULL COMMENT '所属批次ID',
  `log_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'SOWING播种/FERTILIZE施肥/PESTICIDE打药/IRRIGATE灌溉/WEED除草',
  `log_date` date NOT NULL COMMENT '操作日期',
  `material` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '使用物料（肥料/农药名）',
  `dosage` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '用量',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '操作描述',
  `photo_path` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '现场照片路径',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  KEY `idx_farming_log_batch` (`batch_id`) USING BTREE,
  KEY `idx_farming_log_type` (`log_type`) USING BTREE,
  CONSTRAINT `fk_farming_log_batch` FOREIGN KEY (`batch_id`) REFERENCES `crop_batch` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=231 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ROW_FORMAT=DYNAMIC COMMENT='农事操作记录表';

DROP TABLE IF EXISTS `fulfillment_record`;

CREATE TABLE `fulfillment_record` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `batch_id` bigint DEFAULT NULL,
  `dealer_id` bigint DEFAULT NULL,
  `consumer_id` bigint DEFAULT NULL,
  `ship_time` datetime DEFAULT NULL,
  `arrive_time` datetime DEFAULT NULL,
  `quality_flag` varchar(20) DEFAULT 'OK',
  `aftersale_hours` decimal(6,2) DEFAULT NULL,
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_fulfill_batch` (`batch_id`),
  KEY `idx_fulfill_consumer` (`consumer_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='履约记录表';

DROP TABLE IF EXISTS `knowledge_doc`;

CREATE TABLE `knowledge_doc` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '知识标题',
  `category` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '分类：法规标准/种植标准/储存保鲜/检测知识/流通标准/消费科普',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '知识正文（喂给大模型的片段）',
  `source` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '依据来源（标准号/发布机构/平台整理）',
  `doc_version` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '知识版本（标准版本或整理月份）',
  `embedding` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '向量（JSON 数组，text-embedding-v3 生成，应用自动回写）',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  KEY `idx_knowledge_category` (`category`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=127 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ROW_FORMAT=DYNAMIC COMMENT='农事知识库（AI RAG 检索）';

DROP TABLE IF EXISTS `scan_log`;

CREATE TABLE `scan_log` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `batch_id` bigint DEFAULT NULL,
  `trace_code` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ip` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `user_agent` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `scan_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `consumer_id` bigint DEFAULT NULL,
  `scene` varchar(20) DEFAULT 'PACKAGE',
  PRIMARY KEY (`id`) USING BTREE,
  KEY `idx_scan_log_batch` (`batch_id`) USING BTREE,
  KEY `idx_scan_log_time` (`scan_time`) USING BTREE,
  CONSTRAINT `fk_scan_log_batch` FOREIGN KEY (`batch_id`) REFERENCES `crop_batch` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=354 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ROW_FORMAT=DYNAMIC COMMENT='扫码记录表';

DROP TABLE IF EXISTS `sys_user`;

CREATE TABLE `sys_user` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '登录账号',
  `password` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '密码（BCrypt 哈希，启动时由 MD5 迁移）',
  `real_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '真实姓名/企业名',
  `role` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '角色：farmer农户/dealer经销商/admin管理员',
  `phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '联系电话',
  `address` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '地址',
  `avatar` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '头像图片路径',
  `status` tinyint DEFAULT '1' COMMENT '状态：1启用 0禁用',
  `deleted` tinyint DEFAULT '0' COMMENT '软删除：0正常 1已删除',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `username` (`username`) USING BTREE,
  KEY `idx_sys_user_role` (`role`) USING BTREE,
  KEY `idx_sys_user_phone` (`phone`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ROW_FORMAT=DYNAMIC COMMENT='系统用户表';

DROP TABLE IF EXISTS `trace_record`;

CREATE TABLE `trace_record` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `batch_id` bigint NOT NULL COMMENT '批次ID',
  `from_user` bigint DEFAULT NULL COMMENT '上家操作人ID',
  `to_user` bigint DEFAULT NULL COMMENT '下家操作人ID',
  `type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'HARVEST采收/INBOUND入库/OUTBOUND出库/SALE销售',
  `quantity` decimal(10,2) DEFAULT NULL COMMENT '数量（斤）',
  `location` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '操作地点',
  `operate_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
  `remark` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '备注',
  `prev_hash` varchar(64) DEFAULT NULL COMMENT '上一条记录的哈希（链首为 GENESIS）',
  `record_hash` varchar(64) DEFAULT NULL COMMENT '本条记录的 SHA-256 哈希',
  PRIMARY KEY (`id`) USING BTREE,
  KEY `idx_trace_record_batch` (`batch_id`) USING BTREE,
  KEY `idx_trace_record_from` (`from_user`) USING BTREE,
  KEY `idx_trace_record_to` (`to_user`) USING BTREE,
  KEY `idx_trace_record_type` (`type`) USING BTREE,
  CONSTRAINT `fk_trace_record_batch` FOREIGN KEY (`batch_id`) REFERENCES `crop_batch` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_trace_record_from` FOREIGN KEY (`from_user`) REFERENCES `sys_user` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_trace_record_to` FOREIGN KEY (`to_user`) REFERENCES `sys_user` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=5129 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ROW_FORMAT=DYNAMIC COMMENT='流转记录表';

DROP TABLE IF EXISTS `trust_promise`;

CREATE TABLE `trust_promise` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `batch_id` bigint NOT NULL,
  `farmer_id` bigint DEFAULT NULL,
  `promise_type` varchar(30) DEFAULT NULL,
  `promise_value` varchar(100) DEFAULT NULL,
  `evidence_path` varchar(200) DEFAULT NULL,
  `status` varchar(20) DEFAULT 'ACTIVE',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_promise_batch` (`batch_id`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='批次信任承诺表';

SET FOREIGN_KEY_CHECKS = 1;
