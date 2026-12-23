# -*- coding: utf-8 -*-
"""独立按后端 verify 口径复核本地库哈希链，输出每条 ok 与失败原因。"""
import hashlib, subprocess
from decimal import Decimal

MYSQL = r"C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
DB, USER, PWD = "nongyeplus", "root", "123456"
GENESIS = "GENESIS"

def n(v): return "" if v is None or v == "NULL" else str(v)
def qty(v):
    if v in (None, ""): return ""
    return format(Decimal(str(v)).normalize(), "f")
def sha(t): return hashlib.sha256(t.encode("utf-8")).hexdigest()

def run(sql):
    o = subprocess.run([MYSQL, f"-u{USER}", f"-p{PWD}", DB, "-N", "-B", "-e", sql],
                       capture_output=True, text=True, encoding="utf-8")
    if o.returncode != 0: raise RuntimeError(o.stderr)
    return [x.split("\t") for x in o.stdout.strip().splitlines()]

rows = run("SELECT id,batch_id,type,quantity,operate_time,from_user,to_user,location,remark,prev_hash,record_hash FROM trace_record ORDER BY batch_id,id")
groups = {}
for r in rows:
    while len(r) < 11: r.append("NULL")
    groups.setdefault(r[1], []).append(r)

total_ok = total_bad = 0
for batch, lst in sorted(groups.items(), key=lambda x: int(x[0])):
    lst.sort(key=lambda x: int(x[0]))
    expect_prev = GENESIS
    for r in lst:
        rid, bid, typ, q, tm, fu, tu, loc, rm, prev, rec = r
        payload = f"{n(bid)}|{n(typ)}|{qty(q)}|{n(tm)}|{n(fu)}|{n(tu)}|{n(loc)}|{n(rm)}"
        expect = sha(payload + "|" + expect_prev)
        ok = (expect == rec) and (expect_prev == prev)
        if ok: total_ok += 1
        else:
            total_bad += 1
            reason = "prev断裂" if expect == rec else "内容不符"
            print(f"  批次{batch} id={rid} [{reason}] expect={expect[:12]} rec={rec[:12]} prev={prev[:10]}")
        expect_prev = rec
print(f"通过={total_ok} 失败={total_bad} 总数={len(rows)}")
