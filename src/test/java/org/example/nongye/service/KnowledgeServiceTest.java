package org.example.nongye.service;

import org.example.nongye.entity.KnowledgeDoc;
import org.example.nongye.mapper.KnowledgeDocMapper;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.test.util.ReflectionTestUtils;

import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.when;

/**
 * RAG 知识检索测试：知识库为空、关键词降级、topK 截断
 * 未配置 API Key 时走关键词降级路径，保证演示环境无网络也能给出来源。
 */
@ExtendWith(MockitoExtension.class)
class KnowledgeServiceTest {

    @InjectMocks
    private KnowledgeService service;
    @Mock
    private KnowledgeDocMapper docMapper;

    private KnowledgeDoc doc(long id, String title, String content, String category) {
        KnowledgeDoc d = new KnowledgeDoc();
        d.setId(id);
        d.setTitle(title);
        d.setContent(content);
        d.setCategory(category);
        d.setSource("GB 2763-2021");
        d.setDocVersion("2021");
        return d;
    }

    @Test
    @DisplayName("知识库为空 → 返回空列表，不抛异常")
    void emptyLibraryReturnsEmpty() {
        ReflectionTestUtils.setField(service, "apiKey", "");
        when(docMapper.selectAll()).thenReturn(List.of());

        assertTrue(service.search("农药残留限量", 5).isEmpty());
    }

    @Test
    @DisplayName("无 Key 时降级为关键词匹配，命中标题/正文")
    void keywordFallbackMatches() {
        ReflectionTestUtils.setField(service, "apiKey", "");
        when(docMapper.selectAll()).thenReturn(List.of(
                doc(1, "农药残留限量标准", "GB 2763 规定黄瓜中毒死蜱限量为 0.02 mg/kg", "检测"),
                doc(2, "采收储运规范", "采收后应在 24 小时内冷链入库", "流通")));

        List<Map<String, Object>> hits = service.search("农药残留", 5);

        assertEquals(1, hits.size());
        assertEquals("农药残留限量标准", hits.get(0).get("title"));
        assertEquals("GB 2763-2021", hits.get(0).get("source"));
    }

    @Test
    @DisplayName("关键词完全不命中 → 返回空（不做无关召回）")
    void noKeywordHitReturnsEmpty() {
        ReflectionTestUtils.setField(service, "apiKey", "");
        when(docMapper.selectAll()).thenReturn(List.of(doc(1, "农药残留限量标准", "限量 0.02 mg/kg", "检测")));

        assertTrue(service.search("今天天气怎么样", 5).isEmpty());
    }

    @Test
    @DisplayName("命中多条时按 topK 截断")
    void topKTruncates() {
        ReflectionTestUtils.setField(service, "apiKey", "");
        when(docMapper.selectAll()).thenReturn(List.of(
                doc(1, "农药残留限量标准", "黄瓜毒死蜱 0.02", "检测"),
                doc(2, "农药安全间隔期", "农药施用后需间隔 7 天", "种植"),
                doc(3, "农药储存规范", "农药应单独存放", "种植")));

        assertEquals(2, service.search("农药", 2).size());
    }
}