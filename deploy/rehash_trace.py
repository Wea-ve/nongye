# -*- coding: utf-8 -*-
"""
按后端 TraceChainService 规则重算 trace_record 哈希链。
背景：seed_demo.sql 日期归一化平移了 operate_time，但 record_hash 仍按旧时间计算，
verify 重算对不上，导致溯源页整链显示"校验失败/疑似被修改"。
本脚本与服务端 payload 顺序保持一致：
  batchId|type|qty|time|fromUser|toUser|location|remark
  record_hash = SHA256(payload + "|" + prev_hash)
用法：
  python deploy/rehash_trace.py            # 只读预览：逐条对比旧/新哈希与校验结果
  python deploy/rehash_trace.py --apply    # 写回本地库 prev_hash/record_hash
连接：localhost:3306/nongyeplus root/123456
"""
import sys
import hashlib
import subprocess
from decimal import Decimal, ROUND_DOWN

MYSQL = r"C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
DB = "nongyeplus"
USER = "root"
PWD = "123456"
GENESIS = "GENESIS"

APPLY = "--apply" in sys.argv


def qty(v):
    if v is None or v == "":
        return ""
    return format(Decimal(str(v)).normalize(), "f")


def n(v):
    return "" if v is None or v == "NULL" else str(v)


def run(sql):
    out = subprocess.run(
        [MYSQL, f"-u{USER}", f"-p{PWD}", DB, "-N", "-B", "-e", sql],
        capture_output=True, text=True, encoding="utf-8",
    )
    if out.returncode != 0:
        raise RuntimeError(out.stderr)
    return out.stdout.strip().splitlines()


def payload(r):
    rid, batch_id, typ, q, t, fu, tu, loc, rm, prev, rec = r
    # 数量规范化：stripTrailingZeros，与后端 BigDecimal.stripTrailingZeros().toPlainString() 对齐
    qv = Decimal(str(q)).normalize() if q not in (None, "", "NULL") else None
    qs = "" if qv is None else format(qv, "f")
    return f"{n(batch_id)}|{n(typ)}|{qs}|{n(t)}|{n(fu)}|{n(tu)}|{n(loc)}|{n(rm)}"


def sha256(text):
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


def main():
    rows = run(
        "SELECT id,batch_id,type,quantity,operate_time,from_user,to_user,location,remark,prev_hash,record_hash "
        "FROM trace_record ORDER BY batch_id,id;"
    )
    records = []
    for line in rows:
        parts = line.split("\t")
        # 补齐可能为空的列
        while len(parts) < 11:
            parts.append("NULL")
        records.append(parts)

    # 按 batch_id 分组，保持 id 顺序
    groups = {}
    for r in records:
        groups.setdefault(r[1], []).append(r)

    total_ok = 0
    total_bad = 0
    fixes = []  # (id, prev, rec)
    for batch, lst in sorted(groups.items(), key=lambda x: int(x[0])):
        lst.sort(key=lambda x: int(x[0]))
        prev = GENESIS
        for r in lst:
            rid = r[0]
            old_prev, old_rec = r[9], r[10]
            p = payload(r)
            new_rec = sha256(p + "|" + prev)
            new_prev = prev
            # 校验当前库内哈希是否与当前数据重算一致（服务端 verify 同口径）
            expect_cur = sha256(p + "|" + old_prev)
            cur_ok = (expect_cur == old_rec) and (old_prev == prev)
            if cur_ok:
                total_ok += 1
            else:
                total_bad += 1
            fixes.append((rid, new_prev, new_rec, old_rec, new_rec))
            prev = new_rec

    print(f"批次组数={len(groups)}  记录数={len(records)}  旧链通过={total_ok}  旧链失败={total_bad}")
    for rid, new_prev, new_rec, old_rec, new_rec in fixes:
        flag = "同" if old_rec == new_rec else "改"
        print(f"  id={rid} [{flag}] old={old_rec[:12]} new={new_rec[:12]} prev={new_prev[:10]}")

    if APPLY:
        for rid, new_prev, new_rec, _, _ in fixes:
            run(f"UPDATE trace_record SET prev_hash='{new_prev}', record_hash='{new_rec}' WHERE id={rid};")
        print(f"已写回 {len(fixes)} 条哈希。")
    else:
        print("（预览模式，未写库；加 --apply 写回）")


if __name__ == "__main__":
    main()
