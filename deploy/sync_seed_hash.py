# -*- coding: utf-8 -*-
"""把本地库当前 trace_record 的 prev_hash/record_hash 回填进 sql/seed_demo.sql 的 INSERT。
字段顺序：id, batch_id, from_user, to_user, type, quantity, location, operate_time, remark, prev_hash, record_hash
只替换 trace_record 这一条 INSERT 内的哈希两列，其余表与归一化段不动。"""
import re, subprocess, sys

MYSQL = r"C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
DB, USER, PWD = "nongyeplus", "root", "123456"
SEED = r"D:\若依\nongye\sql\seed_demo.sql"

def run(sql):
    o = subprocess.run([MYSQL, f"-u{USER}", f"-p{PWD}", DB, "-N", "-B", "-e", sql],
                       capture_output=True, text=True, encoding="utf-8")
    if o.returncode != 0: raise RuntimeError(o.stderr)
    out = {}
    for line in o.stdout.strip().splitlines():
        p = line.split("\t")
        out[int(p[0])] = (p[1], p[2])
    return out

hashes = run("SELECT id, prev_hash, record_hash FROM trace_record ORDER BY id")
print(f"本地库哈希记录数: {len(hashes)}")

text = open(SEED, encoding="utf-8").read()

def replace_match(m):
    inner = m.group(1)
    # 顶层按逗号切（括号内逗号已被引号保护，本 VALUES 无嵌套函数括号）
    parts = inner.split(",")
    rid = int(parts[0])
    if rid not in hashes:
        return m.group(0)
    prev, rec = hashes[rid]
    parts[9] = f"'{prev}'"
    parts[10] = f"'{rec}'"
    return "(" + ",".join(parts) + ")"

# 只作用于 trace_record INSERT 段：定位该行
lines = text.split("\n")
for i, ln in enumerate(lines):
    if ln.startswith("INSERT INTO `trace_record`"):
        head, _, vals = ln.partition("VALUES ")
        lines[i] = head + "VALUES " + re.sub(r"\(([^()]*)\)", replace_match, vals)
        break
open(SEED, "w", encoding="utf-8").write("\n".join(lines))
print("种子 trace_record 哈希已回填。")
