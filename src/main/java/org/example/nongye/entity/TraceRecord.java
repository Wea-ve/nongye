package org.example.nongye.entity;

import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
public class TraceRecord {
    private Long id;
    private Long batchId;
    private Long fromUser;
    private Long toUser;
    private String type;     // HARVEST/INBOUND/OUTBOUND/SALE
    private BigDecimal quantity;
    private String location;
    private LocalDateTime operateTime;
    private String remark;

    /** 哈希链：上一条记录的哈希（链首为 GENESIS） */
    private String prevHash;
    /** 哈希链：本条记录的 SHA-256 */
    private String recordHash;

    // 联表
    private String fromUserName;
    private String toUserName;
    private String typeName;
    private String batchNo;
    private String cropName;
}
