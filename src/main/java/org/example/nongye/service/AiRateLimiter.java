package org.example.nongye.service;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicInteger;

/**
 * AI 调用限流与成本计量（内存级，单实例部署足够）
 * 规则：同一会话每分钟 {@link #MINUTE_LIMIT} 次、每日 {@link #DAY_LIMIT} 次，超限直接拒绝，避免刷接口烧钱。
 * 计量：按字符数估算 token（中文约 1 字 ≈ 1.5 token），按 qwen-plus 单价折算花费并写日志。
 */
@Service
public class AiRateLimiter {

    private static final Logger log = LoggerFactory.getLogger(AiRateLimiter.class);

    /** 单会话每分钟上限 */
    public static final int MINUTE_LIMIT = 10;
    /** 单会话每日上限 */
    public static final int DAY_LIMIT = 200;
    /** qwen-plus 参考单价（元/千 token，输入 0.0008 输出 0.002，取综合值便于估算） */
    private static final double PRICE_PER_1K = 0.0012;

    private static class Counter {
        long minuteKey;
        AtomicInteger minute = new AtomicInteger();
        LocalDate day = LocalDate.now();
        AtomicInteger daily = new AtomicInteger();
    }

    private final Map<String, Counter> counters = new ConcurrentHashMap<>();
    private final Map<String, double[]> cost = new ConcurrentHashMap<>();

    /** 放行返回 null，超限返回给用户看的提示语 */
    public String acquire(String sessionId) {
        String key = sessionId == null || sessionId.isBlank() ? "anonymous" : sessionId;
        Counter c = counters.computeIfAbsent(key, k -> new Counter());
        long nowMinute = System.currentTimeMillis() / 60000;
        synchronized (c) {
            if (c.minuteKey != nowMinute) {
                c.minuteKey = nowMinute;
                c.minute.set(0);
            }
            LocalDate today = LocalDate.now();
            if (!today.equals(c.day)) {
                c.day = today;
                c.daily.set(0);
            }
            int perMinute = c.minute.incrementAndGet();
            int perDay = c.daily.incrementAndGet();
            if (perMinute > MINUTE_LIMIT || perDay > DAY_LIMIT) {
                log.warn("AI 限流触发 session={} 本分钟={} 今日={}", key, perMinute, perDay);
                return "提问太频繁了，请稍等一会儿再问（每分钟最多 " + MINUTE_LIMIT + " 次）。";
            }
        }
        return null;
    }

    /** 记一次调用的 token 估算与花费，返回本次估算花费（元） */
    public double record(String sessionId, String question, String reply) {
        int inChars = question == null ? 0 : question.length();
        int outChars = reply == null ? 0 : reply.length();
        int tokens = (int) Math.ceil((inChars + outChars) * 1.5);
        double yuan = tokens / 1000.0 * PRICE_PER_1K;
        String key = sessionId == null || sessionId.isBlank() ? "anonymous" : sessionId;
        double[] total = cost.computeIfAbsent(key, k -> new double[2]);
        synchronized (total) {
            total[0] += tokens;
            total[1] += yuan;
        }
        log.info("AI 用量 session={} tokens≈{} 本次≈{}元 会话累计≈{}元", key, tokens,
                String.format("%.5f", yuan), String.format("%.4f", total[1]));
        return yuan;
    }

    /** 当前会话累计花费（元），供调试/验收查看 */
    public double totalCost(String sessionId) {
        double[] total = cost.get(sessionId == null || sessionId.isBlank() ? "anonymous" : sessionId);
        return total == null ? 0 : total[1];
    }
}