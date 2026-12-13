package org.example.nongye.service;

import org.example.nongye.entity.TrustPromise;
import org.example.nongye.mapper.*;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.when;

/**
 * 信任承诺兑现判定测试：兑现比例 → 附加分（0-10）
 */
@ExtendWith(MockitoExtension.class)
class TrustPromiseServiceTest {

    @InjectMocks
    private TrustPromiseService service;
    @Mock
    private TrustPromiseMapper trustPromiseMapper;
    @Mock
    private TraceRecordMapper traceRecordMapper;
    @Mock
    private FulfillmentRecordMapper fulfillmentRecordMapper;
    @Mock
    private CropBatchMapper cropBatchMapper;
    @Mock
    private ComplaintMapper complaintMapper;
    @Mock
    private DetectionReportMapper reportMapper;

    private TrustPromise promise(String type, String value) {
        TrustPromise p = new TrustPromise();
        p.setPromiseType(type);
        p.setPromiseValue(value);
        return p;
    }

    @Test
    @DisplayName("无承诺 → 承诺分 0")
    void noPromiseScoresZero() {
        when(trustPromiseMapper.selectByBatch(1L)).thenReturn(List.of());
        assertEquals(0, service.computePromiseScore(1L));
    }

    @Test
    @DisplayName("质量承诺 + 有合格检测报告 → 兑现 10 分")
    void qualityPromiseFulfilled() {
        when(trustPromiseMapper.selectByBatch(1L)).thenReturn(List.of(promise("QUALITY", "第三方检测合格")));
        when(traceRecordMapper.selectByBatchId(1L)).thenReturn(List.of());
        when(reportMapper.selectByBatchId(1L)).thenReturn(List.of(ReportStub.qualified("合格")));

        assertEquals(10, service.computePromiseScore(1L));
    }

    @Test
    @DisplayName("质量承诺但报告不合格 → 未兑现 0 分")
    void qualityPromiseFailed() {
        when(trustPromiseMapper.selectByBatch(1L)).thenReturn(List.of(promise("QUALITY", "第三方检测合格")));
        when(traceRecordMapper.selectByBatchId(1L)).thenReturn(List.of());
        when(reportMapper.selectByBatchId(1L)).thenReturn(List.of(ReportStub.qualified("不合格")));

        assertEquals(0, service.computePromiseScore(1L));
    }

    @Test
    @DisplayName("一条兑现一条未兑现 → 兑现比例 50% → 5 分")
    void halfFulfilled() {
        when(trustPromiseMapper.selectByBatch(1L)).thenReturn(List.of(
                promise("QUALITY", "第三方检测合格"),
                promise("HARVEST_DATE", "按承诺日期采收")));
        when(traceRecordMapper.selectByBatchId(1L)).thenReturn(List.of());
        when(cropBatchMapper.selectById(1L)).thenReturn(new org.example.nongye.entity.CropBatch());
        when(reportMapper.selectByBatchId(1L)).thenReturn(List.of(ReportStub.qualified("合格")));

        assertEquals(5, service.computePromiseScore(1L));
    }

    /** 构造检测报告的简单工厂，避免测试里堆 setter */
    static class ReportStub {
        static org.example.nongye.entity.DetectionReport qualified(String result) {
            org.example.nongye.entity.DetectionReport r = new org.example.nongye.entity.DetectionReport();
            r.setResult(result);
            r.setReportNo("BG-2026-001");
            return r;
        }
    }
}