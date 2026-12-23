# -*- coding: utf-8 -*-
"""校验种子 trace_record 哈希与本地库是否一致。"""
import re, subprocess, hashlib
from decimal import Decimal
MYSQL = r"C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
DB, USER, PWD = "nongyeplus", "root", "123456"
SEED = r"D:\若依\nongye\sql\seed_demo.sql"

o = subprocess.run([MYSQL, f"-u{USER}", f"-p{PWD}", DB, "-N", "-B",
    "-e", "SELECT id,batch_id,type,quantity,operate_time,from_user,to_user,location,remark,prev_hash,record_hash FROM trace_record ORDER BY id"],
    capture_output=True, text=True, encoding="utf-8")
rows = [x.split("\t") for x in o.stdout.strip().splitlines()]

text = open(SEED, encoding="utf-8").read()
line = next(l for l in text.split("\n") if l.startswith("INSERT INTO `trace_record`"))
vals = line.partition("VALUES ")[2]
tuples = re.findall(r"\(([^()]*)\)", vals)
seed = {}
for t in tuples:
    p = t.split(",")
    seed[int(p[0])] = (p[9].strip("'"), p[10].strip("'"))

mismatch = 0
for r in rows:
    rid = int(r[0])
    if rid not in seed:
        print(f"种子缺 id {rid}"); mismatch += 1; continue
    sp, sr = seed[rid]
    if sp != r[9] or sr != r[10]:
        mismatch += 1
        print(f"id {rid} 不一致: seed prev={sp[:10]} rec={sr[:10]} | db prev={r[9][:10]} rec={r[10][:10]}")
print(f"总数={len(rows)} 不一致={mismatch}")
