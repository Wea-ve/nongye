package org.example.nongye.service;

import org.example.nongye.entity.CropBatch;
import org.example.nongye.entity.DetectionReport;
import org.example.nongye.entity.FarmingLog;
import org.example.nongye.entity.TraceRecord;
import org.example.nongye.mapper.*;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.when;

/**
 * AI 可信指数（确定性规则引擎）测试
 * 五个维度分别给分，总分决定 GREEN/YELLOW/RED，测试锁定各维度的扣分逻辑。
 */
@ExtendWith(MockitoExtension.class)
class TrustScoreServiceTest {

    @InjectMocks
    private TrustScoreService service;
    @Mock
    private CropBatchMapper batchMapper;
    @Mock
    private FarmingLogMapper farmingLogMapper;
    @Mock
    private TraceRecordMapper traceRecordMapper;
    @Mock
    private DetectionReportMapper reportMapper;

    private final Long BATCH_ID = 100L;

    @BeforeEach
    void base() {
        CropBatch batch = new CropBatch();
        batch.setId(BATCH_ID);
        batch.setStatus("HARVESTED");
        batch.setActualHarvestDate(LocalDate.now().minusDays(2));
        when(batchMapper.selectById(BATCH_ID)).thenReturn(batch);
    }

    private FarmingLog log(String type, int daysAgo) {
        FarmingLog l = new FarmingLog();
        l.setLogType(type);
        l.setLogDate(LocalDate.now().minusDays(daysAgo));
        return l;
    }

    private TraceRecord trace(String type) {
        TraceRecord t = new TraceRecord();
        t.setType(type);
        t.setOperateTime(LocalDateTime.now().minusDays(1));
        return t;
    }

    private DetectionReport report(String result) {
        DetectionReport r = new DetectionReport();
        r.setReportNo("BG-2026-001");
        r.setInstitution("省农科院检测中心");
        r.setReportDate(LocalDate.now().minusDays(3));
        r.setResult(result);
        return r;
    }

    @SuppressWarnings("unchecked")
    private Map<String, Object> itemOf(Map<String, Object> result, String key) {
        List<Map<String, Object>> items = (List<Map<String, Object>>) result.get("items");
        return items.stream().filter(i -> key.equals(i.get("key"))).findFirst().orElseThrow();
    }

    @Test
    @DisplayName("数据齐全 + 检测合格 + 链路完整 → 高可信（GREEN）")
    void fullDataShouldBeGreen() {
        List<FarmingLog> logs = new ArrayList<>(List.of(
                log("SOWING", 80), log("FERTILIZE", 60), log("PESTICIDE", 20), log("IRRIGATE", 10)));
        when(farmingLogMapper.selectByBatchId(BATCH_ID)).thenReturn(logs);
        when(reportMapper.selectByBatchId(BATCH_ID)).thenReturn(List.of(report("合格")));
        when(traceRecordMapper.selectByBatchId(BATCH_ID))
                .thenReturn(List.of(trace("HARVEST"), trace("INBOUND"), trace("OUTBOUND")));

        Map<String, Object> r = service.evaluate(BATCH_ID);

        assertNotNull(r);
        assertEquals("GREEN", r.get("level"));
        assertTrue((Integer) r.get("score") >= 80);
        assertEquals(30, itemOf(r, "detection").get("score"));
        assertEquals(20, itemOf(r, "farming").get("score"));
        assertEquals(20, itemOf(r, "interval").get("score"));
        assertEquals(20, itemOf(r, "trace").get("score"));
    }

    @Test
    @DisplayName("无检测报告 → 检测维度 0 分并给出原因")
    void missingReportLosesDetectionScore() {
        when(farmingLogMapper.selectByBatchId(BATCH_ID)).thenReturn(List.of(log("SOWING", 30)));
        when(reportMapper.selectByBatchId(BATCH_ID)).thenReturn(List.of());
        when(traceRecordMapper.selectByBatchId(BATCH_ID)).thenReturn(List.of(trace("HARVEST")));

        Map<String, Object> r = service.evaluate(BATCH_ID);
        Map<String, Object> detection = itemOf(r, "detection");

        assertEquals(0, detection.get("score"));
        assertTrue(detection.get("detail").toString().contains("尚未上传"));
    }

    @Test
    @DisplayName("检测结论非合格 → 仅 5 分并标记 RED")
    void unqualifiedReportOnlyFivePoints() {
        when(farmingLogMapper.selectByBatchId(BATCH_ID)).thenReturn(List.of(log("SOWING", 30)));
        when(reportMapper.selectByBatchId(BATCH_ID)).thenReturn(List.of(report("不合格")));
        when(traceRecordMapper.selectByBatchId(BATCH_ID)).thenReturn(List.of(trace("HARVEST")));

        Map<String, Object> detection = itemOf(service.evaluate(BATCH_ID), "detection");

        assertEquals(5, detection.get("score"));
        assertEquals("RED", detection.get("level"));
    }

    @Test
    @DisplayName("缺少施肥/打药/灌溉 → 农事维度按每条 5 分递减")
    void missingFarmingLogsDecreaseScore() {
        when(farmingLogMapper.selectByBatchId(BATCH_ID)).thenReturn(List.of(log("SOWING", 30)));
        when(reportMapper.selectByBatchId(BATCH_ID)).thenReturn(List.of(report("合格")));
        when(traceRecordMapper.selectByBatchId(BATCH_ID)).thenReturn(List.of(trace("HARVEST")));

        Map<String, Object> farming = itemOf(service.evaluate(BATCH_ID), "farming");

        assertEquals(5, farming.get("score"));
        assertTrue(farming.get("detail").toString().contains("施肥"));
    }

    @Test
    @DisplayName("只有采收、无入库出库 → 流转维度仅 8 分并提示不完整")
    void incompleteTraceScoresEight() {
        when(farmingLogMapper.selectByBatchId(BATCH_ID)).thenReturn(List.of(log("SOWING", 30)));
        when(reportMapper.selectByBatchId(BATCH_ID)).thenReturn(List.of(report("合格")));
        when(traceRecordMapper.selectByBatchId(BATCH_ID)).thenReturn(List.of(trace("HARVEST")));

        Map<String, Object> trace = itemOf(service.evaluate(BATCH_ID), "trace");

        assertEquals(8, trace.get("score"));
        assertTrue(trace.get("detail").toString().contains("不完整"));
    }

    @Test
    @DisplayName("采收后仍有打药记录 → 安全间隔期 0 分（严重违规）")
    void pesticideAfterHarvestIsRed() {
        FarmingLog late = log("PESTICIDE", 1); // 采收日为 2 天前，打药在 1 天前
        when(farmingLogMapper.selectByBatchId(BATCH_ID)).thenReturn(List.of(late));
        when(reportMapper.selectByBatchId(BATCH_ID)).thenReturn(List.of(report("合格")));
        when(traceRecordMapper.selectByBatchId(BATCH_ID)).thenReturn(List.of(trace("HARVEST")));

        Map<String, Object> interval = itemOf(service.evaluate(BATCH_ID), "interval");

        assertEquals(0, interval.get("score"));
        assertEquals("RED", interval.get("level"));
    }
}