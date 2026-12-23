package org.example.nongye.service;

import org.example.nongye.entity.TraceRecord;
import org.example.nongye.mapper.TraceRecordMapper;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

/**
 * 流转记录哈希链测试：盖章（seal）、整链校验（verify）、历史补链（backfill）
 * 关键断言：任何字段被改，链式校验必然失败；未上链的历史记录不误判为篡改。
 */
@ExtendWith(MockitoExtension.class)
class TraceChainServiceTest {

    @InjectMocks
    private TraceChainService service;
    @Mock
    private TraceRecordMapper recordMapper;

    private TraceRecord record(long id, String type, String remark, String qty) {
        TraceRecord r = new TraceRecord();
        r.setId(id);
        r.setBatchId(7L);
        r.setType(type);
        r.setRemark(remark);
        r.setQuantity(new BigDecimal(qty));
        r.setLocation("江西上饶");
        r.setFromUser(1L);
        r.setToUser(2L);
        r.setOperateTime(LocalDateTime.of(2026, 11, 1, 9, 30, 0));
        return r;
    }

    /** 模拟数据库：seal 时读历史，写入后再进"库" */
    private List<TraceRecord> mockDb(TraceRecord... init) {
        List<TraceRecord> db = new ArrayList<>(List.of(init));
        when(recordMapper.selectByBatchId(7L)).thenReturn(db);
        return db;
    }

    @Test
    @DisplayName("首条记录以 GENESIS 为前序，哈希为 64 位十六进制")
    void firstRecordSealedWithGenesis() {
        mockDb();
        TraceRecord r = record(1L, "HARVEST", "农户采收", "1500.00");

        service.seal(r);

        assertEquals(TraceChainService.GENESIS, r.getPrevHash());
        assertNotNull(r.getOperateTime());
        assertTrue(r.getRecordHash().matches("[0-9a-f]{64}"));
    }

    @Test
    @DisplayName("第二条记录的 prev_hash 等于第一条的 record_hash，形成链")
    void secondRecordLinksToFirst() {
        List<TraceRecord> db = mockDb();
        TraceRecord first = record(1L, "HARVEST", "农户采收", "1500");
        service.seal(first);
        db.add(first);
        TraceRecord second = record(2L, "INBOUND", "经销商收货入库", "1500");
        second.setOperateTime(first.getOperateTime().plusHours(3));

        service.seal(second);

        assertEquals(first.getRecordHash(), second.getPrevHash());
        assertNotEquals(first.getRecordHash(), second.getRecordHash());
    }

    @Test
    @DisplayName("数量写法不同（1500 / 1500.00）不影响哈希一致性")
    void quantityNormalized() {
        mockDb();
        TraceRecord a = record(1L, "HARVEST", "采收", "1500");
        TraceRecord b = record(1L, "HARVEST", "采收", "1500.00");

        service.seal(a);
        service.seal(b);

        assertEquals(a.getRecordHash(), b.getRecordHash());
    }

    @Test
    @DisplayName("完整未改动的链 → 校验通过")
    void intactChainPasses() {
        List<TraceRecord> db = mockDb();
        TraceRecord first = record(1L, "HARVEST", "农户采收", "1500");
        service.seal(first);
        db.add(first);
        TraceRecord second = record(2L, "INBOUND", "经销商收货入库", "1500");
        second.setOperateTime(first.getOperateTime().plusHours(3));
        service.seal(second);
        db.add(second);

        Map<String, Object> chain = service.verify(7L);

        assertEquals(true, chain.get("ok"));
        assertEquals(2, chain.get("hashed"));
        assertEquals(0, chain.get("legacy"));
        assertNull(chain.get("brokenAt"));
        assertEquals("SHA-256 / prev_hash 链式", chain.get("algorithm"));
    }

    @Test
    @DisplayName("直接改库改掉数量 → 校验失败并定位到被改的那条")
    void tamperedRecordDetected() {
        List<TraceRecord> db = mockDb();
        TraceRecord first = record(1L, "HARVEST", "农户采收", "1500");
        service.seal(first);
        db.add(first);
        TraceRecord second = record(2L, "INBOUND", "经销商收货入库", "1500");
        second.setOperateTime(first.getOperateTime().plusHours(3));
        service.seal(second);
        db.add(second);
        second.setQuantity(new BigDecimal("9")); // 模拟改库

        Map<String, Object> chain = service.verify(7L);

        assertEquals(false, chain.get("ok"));
        assertEquals(2L, chain.get("brokenAt"));
        assertTrue(chain.get("brokenReason").toString().contains("内容与哈希不符"));
    }

    @Test
    @DisplayName("历史记录无哈希 → 标记为 legacy，不判为篡改")
    void legacyRecordsNotJudgedAsTampered() {
        mockDb(record(1L, "HARVEST", "历史采收", "800"));

        Map<String, Object> chain = service.verify(7L);

        assertEquals(0, chain.get("hashed"));
        assertEquals(1, chain.get("legacy"));
        assertNull(chain.get("brokenAt"));
    }

    @Test
    @DisplayName("补链只为空哈希记录盖章并串接，已有哈希不覆盖")
    void backfillOnlyFillsMissing() {
        TraceRecord first = record(1L, "HARVEST", "农户采收", "1500");
        TraceRecord second = record(2L, "INBOUND", "经销商收货入库", "1500");
        mockDb(first, second);

        int fixed = service.backfill(7L);

        assertEquals(2, fixed);
        assertEquals(TraceChainService.GENESIS, first.getPrevHash());
        assertEquals(first.getRecordHash(), second.getPrevHash());
        verify(recordMapper, times(2)).updateChain(anyLong(), anyString(), anyString());

        // 再跑一次不应产生新的补链动作
        int again = service.backfill(7L);
        assertEquals(0, again);
    }

    @Test
    @DisplayName("时间被平移后重盖章 resealAll：整链重新通过校验")
    void resealAllRepairsMovedTime() {
        TraceRecord first = record(1L, "HARVEST", "农户采收", "1500");
        TraceRecord second = record(2L, "INBOUND", "经销商收货入库", "1500");
        service.seal(first);
        second.setOperateTime(first.getOperateTime().plusHours(3));
        service.seal(second);

        // 模拟种子归一化：把时间平移到另一时刻，旧哈希随即失效
        first.setOperateTime(LocalDateTime.of(2026, 12, 23, 8, 30, 0));
        second.setOperateTime(LocalDateTime.of(2026, 12, 23, 9, 10, 0));
        when(recordMapper.selectAllBatchIds()).thenReturn(List.of(7L));
        when(recordMapper.selectRawByBatchId(7L)).thenReturn(List.of(first, second));
        when(recordMapper.selectByBatchId(7L)).thenReturn(List.of(first, second));

        Map<String, Object> brokenBefore = service.verify(7L);
        assertEquals(false, brokenBefore.get("ok"));

        int fixed = service.resealAll();

        assertEquals(2, fixed);
        verify(recordMapper, times(2)).updateChain(anyLong(), anyString(), anyString());

        Map<String, Object> after = service.verify(7L);
        assertEquals(true, after.get("ok"));
        assertEquals(2, after.get("hashed"));
        assertEquals(0, after.get("legacy"));
        assertNull(after.get("brokenAt"));
    }
}