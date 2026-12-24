-- 售后承诺演示数据补丁（幂等，可重复执行）
-- 规则：只有对应批次存在 CLOSED 售后工单，售后承诺才判定为已兑现；
--       无闭环工单的批次不强行写入 AFTER_SALE 承诺，避免页面误显示已兑现。
USE nongyeplus;

-- 1) 修正线上手工误挂到 FRESH 的“坏了包赔”承诺，改为 AFTER_SALE
UPDATE trust_promise
SET promise_type = 'AFTER_SALE',
    evidence_path = '售后承诺依据售后工单闭环结果自动核验'
WHERE promise_value = '坏了包赔'
  AND promise_type <> 'AFTER_SALE';

-- 2) 为已有 CLOSED 售后工单的批次补充售后承诺；不存在闭环工单则不写入
INSERT INTO trust_promise (batch_id, farmer_id, promise_type, promise_value, evidence_path, status, create_time)
SELECT b.id, b.farmer_id, 'AFTER_SALE', '坏了包赔，售后工单闭环后核验兑现结果',
       '售后承诺依据售后工单闭环结果自动核验', 'ACTIVE', NOW()
FROM crop_batch b
WHERE b.id IN (4, 8, 12, 16, 20, 24)
  AND EXISTS (
      SELECT 1 FROM complaint c
      WHERE c.batch_id = b.id AND c.status = 'CLOSED'
  )
  AND NOT EXISTS (
      SELECT 1 FROM trust_promise p
      WHERE p.batch_id = b.id AND p.promise_type = 'AFTER_SALE'
  );
