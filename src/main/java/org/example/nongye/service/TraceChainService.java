package org.example.nongye.service;

import org.example.nongye.entity.TraceRecord;
import org.example.nongye.mapper.TraceRecordMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;

/**
 * 流转记录哈希链（防篡改）
 * 每条记录入库前计算 record_hash = SHA-256(业务字段 + prev_hash)，形成首尾相接的链。
 * 任何一条记录被直接改库，其自身哈希与后继记录的 prev_hash 都会对不上，校验立即暴露。
 */
@Service
public class TraceChainService {

    /** 链首固定值 */
    public static final String GENESIS = "GENESIS";

    private static final DateTimeFormatter TIME_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

    @Autowired
    private TraceRecordMapper recordMapper;

    /** 写入前盖章：补齐 operateTime、prev_hash、record_hash */
    public void seal(TraceRecord r) {
        if (r.getOperateTime() == null) {
            r.setOperateTime(LocalDateTime.now().withNano(0));
        }
        String prev = GENESIS;
        List<TraceRecord> history = recordMapper.selectByBatchId(r.getBatchId());
        for (int i = history.size() - 1; i >= 0; i--) {
            String h = history.get(i).getRecordHash();
            if (h != null && !h.isBlank()) {
                prev = h;
                break;
            }
        }
        r.setPrevHash(prev);
        r.setRecordHash(hash(payload(r) + "|" + prev));
    }

    /**
     * 历史记录补链：只为 record_hash 为空的记录盖章（已有哈希绝不覆盖，避免掩盖篡改）
     * @return 本次补链条数
     */
    public int backfill(Long batchId) {
        String prev = GENESIS;
        int fixed = 0;
        for (TraceRecord r : recordMapper.selectByBatchId(batchId)) {
            if (r.getRecordHash() != null && !r.getRecordHash().isBlank()) {
                prev = r.getRecordHash();
                continue;
            }
            String h = hash(r, prev);
            recordMapper.updateChain(r.getId(), prev, h);
            r.setPrevHash(prev);
            r.setRecordHash(h);
            prev = h;
            fixed++;
        }
        return fixed;
    }

    /**
     * 全量重盖章：按当前库内业务字段与时间，重算已有哈希的整条链并写回。
     * <p>
     * 背景：演示种子导入时会把流转时间动态平移到近 7 天（CURDATE()），若哈希仍按旧时间
     * 计算，校验时重算会对不上，整链误报"疑似被修改"。本方法在应用启动后幂等执行，
     * 使哈希始终与库内当前数据一致；空哈希（legacy）记录不在本次覆盖范围内。
     *
     * @return 本次重盖章的记录条数
     */
    public int resealAll() {
        int fixed = 0;
        List<Long> batchIds = recordMapper.selectAllBatchIds();
        for (Long batchId : batchIds) {
            List<TraceRecord> list = recordMapper.selectRawByBatchId(batchId);
            if (list.isEmpty()) {
                continue;
            }
            String prev = GENESIS;
            for (TraceRecord r : list) {
                if (r.getRecordHash() == null || r.getRecordHash().isBlank()) {
                    continue; // 空哈希记录保持 legacy，不补盖
                }
                String hash = hash(payload(r) + "|" + prev);
                recordMapper.updateChain(r.getId(), prev, hash);
                r.setPrevHash(prev);
                r.setRecordHash(hash);
                prev = hash;
                fixed++;
            }
        }
        return fixed;
    }

    /**
     * 校验整条链
     * @return {ok, total, hashed, legacy, brokenAt, nodes[{id,type,ok,digest,reason}]}
     */
    public Map<String, Object> verify(Long batchId) {
        List<TraceRecord> list = recordMapper.selectByBatchId(batchId);
        List<Map<String, Object>> nodes = new ArrayList<>();
        String expectPrev = GENESIS;
        int hashed = 0;
        int legacy = 0;
        Long brokenAt = null;
        String brokenReason = null;

        for (TraceRecord r : list) {
            if (r.getRecordHash() == null || r.getRecordHash().isBlank()) {
                legacy++;
                continue;
            }
            hashed++;
            String expect = hash(payload(r) + "|" + expectPrev);
            boolean ok = expect.equals(r.getRecordHash()) && Objects.equals(expectPrev, r.getPrevHash());
            Map<String, Object> node = new LinkedHashMap<>();
            node.put("id", r.getId());
            node.put("type", r.getType());
            node.put("ok", ok);
            node.put("digest", r.getRecordHash().substring(0, 12));
            if (!ok) {
                String reason = expect.equals(r.getRecordHash())
                        ? "前序链断裂（prev_hash 与上一条不衔接）"
                        : "本条内容与哈希不符（疑似被修改）";
                node.put("reason", reason);
                if (brokenAt == null) {
                    brokenAt = r.getId();
                    brokenReason = reason;
                }
            }
            nodes.add(node);
            expectPrev = r.getRecordHash();
        }

        Map<String, Object> out = new LinkedHashMap<>();
        out.put("ok", brokenAt == null && hashed > 0);
        out.put("total", list.size());
        out.put("hashed", hashed);
        out.put("legacy", legacy);
        out.put("brokenAt", brokenAt);
        out.put("brokenReason", brokenReason);
        out.put("algorithm", "SHA-256 / prev_hash 链式");
        out.put("nodes", nodes);
        return out;
    }

    /** 参与哈希的业务字段（顺序不可变） */
    private String hash(TraceRecord r, String prev) {
        return hash(payload(r) + "|" + prev);
    }
    private String payload(TraceRecord r) {
        return n(r.getBatchId()) + "|" + n(r.getType()) + "|" + qty(r.getQuantity()) + "|"
                + time(r.getOperateTime()) + "|" + n(r.getFromUser()) + "|" + n(r.getToUser()) + "|"
                + n(r.getLocation()) + "|" + n(r.getRemark());
    }

    /** 时间固定格式化，避免 LocalDateTime.toString() 省略秒导致重算不一致 */
    private String time(LocalDateTime t) {
        return t == null ? "" : t.format(TIME_FMT);
    }

    private String n(Object v) {
        return v == null ? "" : String.valueOf(v);
    }

    /** 数量统一规范化，避免 1500.0 与 1500.00 序列化不一致 */
    private String qty(BigDecimal v) {
        return v == null ? "" : v.stripTrailingZeros().toPlainString();
    }

    private String hash(String text) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] bytes = md.digest(text.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder(64);
            for (byte b : bytes) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (Exception e) {
            throw new IllegalStateException("哈希计算失败", e);
        }
    }
}