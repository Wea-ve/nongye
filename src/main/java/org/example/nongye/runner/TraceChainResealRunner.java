package org.example.nongye.runner;

import org.example.nongye.service.TraceChainService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.CommandLineRunner;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.Map;

/**
 * 启动后自动重盖章哈希链（幂等）。
 * <p>
 * 演示种子导入时会把流转时间动态平移到近 7 天（CURDATE()），若哈希仍按旧时间计算，
 * 溯源页链式校验会整链误报"疑似被修改"。本 Runner 在应用启动后按库内当前数据重算整条链，
 * 使哈希始终与库内一致；重复启动不会产生副作用。
 */
@Component
@Order(20)
public class TraceChainResealRunner implements CommandLineRunner {

    private static final Logger log = LoggerFactory.getLogger(TraceChainResealRunner.class);

    private final TraceChainService chainService;

    public TraceChainResealRunner(TraceChainService chainService) {
        this.chainService = chainService;
    }

    @Override
    public void run(String... args) {
        int fixed = chainService.resealAll();
        if (fixed > 0) {
            log.info("哈希链重盖章完成：共重算 {} 条流转记录", fixed);
        }
    }
}
