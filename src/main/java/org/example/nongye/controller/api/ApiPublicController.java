package org.example.nongye.controller.api;

import org.example.nongye.common.ApiResult;
import org.example.nongye.entity.CropBatch;
import org.example.nongye.mapper.CropBatchMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 公开接口（免登录）：溯源码查询中心
 * 只暴露溯源需要的公开字段，不含农户手机号、地址等隐私信息。
 */
@RestController
@RequestMapping("/api/public")
public class ApiPublicController {

    @Autowired
    private CropBatchMapper batchMapper;

    /**
     * 已生成溯源码的批次列表（批次建档时自动赋码）
     */
    @GetMapping("/trace-codes")
    public ApiResult<List<Map<String, Object>>> traceCodes(@RequestParam(required = false) String keyword) {
        String kw = keyword == null ? "" : keyword.trim().toLowerCase();
        List<CropBatch> all = batchMapper.selectAll();
        List<Map<String, Object>> list = new ArrayList<>();
        for (CropBatch b : all) {
            String code = b.getTraceCode();
            if (code == null || code.isBlank()) {
                continue;
            }
            if (!kw.isEmpty()
                    && !code.toLowerCase().contains(kw)
                    && !contains(b.getBatchNo(), kw)
                    && !contains(b.getCropName(), kw)
                    && !contains(b.getVariety(), kw)
                    && !contains(b.getFarmerName(), kw)) {
                continue;
            }
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("traceCode", code);
            m.put("batchNo", b.getBatchNo());
            m.put("cropName", b.getCropName());
            m.put("variety", b.getVariety());
            m.put("farmerName", b.getFarmerName());
            m.put("landLocation", b.getLandLocation());
            m.put("status", b.getStatus());
            m.put("actualHarvestDate", b.getActualHarvestDate() == null ? null : b.getActualHarvestDate().toString());
            m.put("harvestWeight", b.getHarvestWeight());
            list.add(m);
        }
        // 采收日期新的排前面
        list.sort(Comparator.comparing((Map<String, Object> m) -> (String) m.get("actualHarvestDate"),
                Comparator.nullsLast(Comparator.reverseOrder())));
        return ApiResult.ok(list);
    }

    private boolean contains(String src, String kw) {
        return src != null && src.toLowerCase().contains(kw);
    }
}