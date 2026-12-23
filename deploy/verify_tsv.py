# -*- coding: utf-8 -*-
"""对 TSV 文件按后端 verify 口径复核哈希链（供线上库导出文件使用）。"""
import hashlib, sys
from decimal import Decimal

def n(v): return "" if v is None or v == "NULL" else str(v)
def qty(v):
    if v in (None, "", "NULL"): return ""
    return format(Decimal(str(v)).normalize(), "f")
def sha(t): return hashlib.sha256(t.encode("utf-8")).hexdigest()

path = sys.argv[1]
rows = []
for line in open(path, encoding="utf-8"):
    line = line.rstrip("\n")
    if not line: continue
    r = line.split("\t")
    while len(r) < 11: r.append("NULL")
    rows.append(r)

groups = {}
for r in rows: groups.setdefault(r[1], []).append(r)
ok = bad = 0
for batch, lst in sorted(groups.items(), key=lambda x: int(x[0])):
    lst.sort(key=lambda x: int(x[0]))
    expect_prev = "GENESIS"
    for r in lst:
        rid, bid, typ, q, tm, fu, tu, loc, rm, prev, rec = r
        payload = f"{n(bid)}|{n(typ)}|{qty(q)}|{n(tm)}|{n(fu)}|{n(tu)}|{n(loc)}|{n(rm)}"
        expect = sha(payload + "|" + expect_prev)
        good = (expect == rec) and (expect_prev == prev)
        if good: ok += 1
        else:
            bad += 1
            print(f"  批次{batch} id={rid} {'prev断裂' if expect==rec else '内容不符'} expect={expect[:12]} rec={rec[:12]}")
        expect_prev = rec
print(f"通过={ok} 失败={bad} 总数={len(rows)}")
