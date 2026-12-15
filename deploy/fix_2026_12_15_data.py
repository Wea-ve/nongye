#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
2026-12-15 演示数据一致性修复（一次性运维脚本，可复跑）

修复项：
1) 清理测试残留批次（李四/昌平、4 月种植至今未采收）与账号、投诉
2) 寿光批次统一到上饶，并按后端 TraceChainService 规则重算哈希链
3) 修正 BATCH202604001 的批次号/溯源码（10 月种植写成 04）
4) 为已售出（SOLD）批次补 OUTBOUND 出库节点；寿光黄瓜补 HARVEST+INBOUND
5) 已售罄批次下架清库存；种植中批次不上架
6) 手机号规范化为真实号段
7) 投诉类型统一为英文枚举、修正答非所问的回复

用法（在 Windows 本机）：
    python deploy/fix_2026_12_15_data.py --dry-run   # 只生成 SQL
    python deploy/fix_2026_12_15_data.py             # 生成并执行
"""
import hashlib
import subprocess
import sys
import tempfile
import os

HOST = "root@47.83.143.75"
KEY = r"C:\Users\study\.ssh\id_ed25519"
DB = "nongyeplus"
GENESIS = "GENESIS"


def qty(v):
    """BigDecimal.stripTrailingZeros().toPlainString() 等价实现"""
    if v is None or v == "":
        return ""
    s = str(v).strip()
    if "." in s:
        s = s.rstrip("0").rstrip(".")
    if s in ("-0", ""):
        return "0"
    return s


def sha(text):
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


def payload(r):
    return "|".join([
        str(r["batch_id"]), r["type"] or "", qty(r["quantity"]),
        r["operate_time"] or "", r["from_user"] or "", r["to_user"] or "",
        r["location"] or "", r["remark"] or "",
    ])


def seal(r, prev):
    h = sha(payload(r) + "|" + prev)
    return prev, h


def mysql(sql, raw=False):
    cmd = ["ssh", "-i", KEY, "-o", "StrictHostKeyChecking=no", HOST,
           'mysql -unongye -p"$(cat /tmp/p)" ' + DB + ' --default-character-set=utf8mb4 -N -B -e ' + shq(sql)]
    out = subprocess.run(cmd, capture_output=True)
    if out.returncode != 0:
        raise RuntimeError(out.stderr.decode("utf-8", "ignore"))
    txt = out.stdout.decode("utf-8", "ignore")
    if raw:
        return txt
    rows = []
    for line in txt.strip().split("\n"):
        if not line.strip():
            continue
        rows.append(line.split("\t"))
    return rows


def shq(s):
    return "'" + s.replace("'", "'\"'\"'") + "'"


COLS = "id,batch_id,type,quantity,from_user,to_user,location,remark,operate_time,prev_hash,record_hash"
KEYS = ["id", "batch_id", "type", "quantity", "from_user", "to_user",
        "location", "remark", "operate_time", "prev_hash", "record_hash"]


def fetch_traces():
    rows = mysql("select " + COLS + " from trace_record order by batch_id, id")
    out = []
    for r in rows:
        d = dict(zip(KEYS, [("" if x == "NULL" else x) for x in r]))
        out.append(d)
    return out


def esc(s):
    return "'" + str(s).replace("\\", "\\\\").replace("'", "''") + "'"


def build_sql():
    sql = []
    sql.append("SET NAMES utf8mb4;")
    sql.append("START TRANSACTION;")

    # ---------- 1. 清理测试残留 ----------
    sql.append("-- 1. 清理测试残留（李四/昌平两批、4 月种植至今未采收的黄瓜）")
    sql.append("UPDATE crop_batch SET deleted = 1, on_sale = 0 WHERE id IN (2,3,4);")
    for t in ("trace_record", "detection_report", "trust_promise", "farming_log"):
        sql.append("DELETE FROM %s WHERE batch_id IN (2,3,4);" % t)
    sql.append("DELETE FROM complaint WHERE id IN (2,4);")
    sql.append("UPDATE sys_user SET deleted = 1, phone = '13907930009' WHERE username = 'lisi';")
    sql.append("-- 寿光黄瓜的 FRESH 承诺无兑现证据，移除避免出现“承诺未兑现”")
    sql.append("DELETE FROM trust_promise WHERE batch_id = 5;")

    # ---------- 2. 产地统一 + 编码修正 ----------
    sql.append("-- 2. 产地统一到上饶（张建国/李秀兰不再跨省），修正 10 月种植却写成 04 的编码")
    sql.append("UPDATE crop_batch SET land_location = '江西省上饶市信州区沙溪镇' WHERE id IN (1,5);")
    sql.append("UPDATE crop_batch SET batch_no = 'BATCH2026D044', trace_code = 'TZ26D105755' WHERE id = 5;")

    # ---------- 3. 重算 batch 1 哈希链（地点改写） ----------
    traces = fetch_traces()
    b1 = [t for t in traces if t["batch_id"] == "1"]
    b1.sort(key=lambda x: int(x["id"]))
    new_loc = {
        "1": ("上饶市信州区沙溪镇3号大棚", "采收西红柿2000斤"),
        "2": ("上饶市信州区农产品物流园A区12号", "张建国卖给绿丰果蔬批发"),
        "3": ("上饶物流园→哈尔滨哈达市场", "绿丰批发发往哈尔滨鲜达商超"),
        "8": ("哈尔滨南岗区社区团购点", "发往哈尔滨南岗区社区团购"),
    }
    sql.append("-- 3. 重算主演示批次(BATCH2026D043)哈希链")
    prev = GENESIS
    for t in b1:
        if t["id"] in new_loc:
            t["location"], t["remark"] = new_loc[t["id"]]
        p, h = seal(t, prev)
        sql.append("UPDATE trace_record SET location=%s, remark=%s, prev_hash=%s, record_hash=%s WHERE id=%s;"
                   % (esc(t["location"]), esc(t["remark"]), esc(p), esc(h), t["id"]))
        prev = h

    # ---------- 4. 补流转节点 ----------
    sql.append("-- 4a. 寿光→上饶 黄瓜批次补 HARVEST + INBOUND")
    tail5 = GENESIS
    prev5, h5a = seal({"batch_id": "5", "type": "HARVEST", "quantity": "420.00",
                       "operate_time": "2026-12-02 08:30:00", "from_user": "2", "to_user": "",
                       "location": "上饶市信州区沙溪镇3号大棚", "remark": "采收黄瓜420斤"}, tail5)
    sql.append("INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, remark, operate_time, prev_hash, record_hash) VALUES (5,2,NULL,'HARVEST',420.00,%s,%s,'2026-12-02 08:30:00',%s,%s);"
               % (esc("上饶市信州区沙溪镇3号大棚"), esc("采收黄瓜420斤"), esc(prev5), esc(h5a)))
    prev5, h5b = seal({"batch_id": "5", "type": "INBOUND", "quantity": "420.00",
                       "operate_time": "2026-12-02 14:00:00", "from_user": "2", "to_user": "4",
                       "location": "上饶市信州区农产品物流园A区12号", "remark": "张建国卖给绿丰果蔬批发"}, h5a)
    sql.append("INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, remark, operate_time, prev_hash, record_hash) VALUES (5,2,4,'INBOUND',420.00,%s,%s,'2026-12-02 14:00:00',%s,%s);"
               % (esc("上饶市信州区农产品物流园A区12号"), esc("张建国卖给绿丰果蔬批发"), esc(prev5), esc(h5b)))

    sql.append("-- 4b. 已售出批次补 OUTBOUND 出库节点（此前只有 HARVEST，卖掉了却没有出库记录）")
    sold = mysql("select b.id,b.crop_name,b.actual_harvest_date,b.stock from crop_batch b "
                 "where b.deleted=0 and b.status='SOLD' and (select count(*) from trace_record t where t.batch_id=b.id)<3 order by b.id")
    for sid, crop, hdate, stock in sold:
        rows = [t for t in traces if t["batch_id"] == sid]
        rows.sort(key=lambda x: int(x["id"]))
        prev = rows[-1]["record_hash"] if rows and rows[-1]["record_hash"] else GENESIS
        from datetime import datetime, timedelta
        ot = (datetime.strptime(hdate, "%Y-%m-%d") + timedelta(days=2)).strftime("%Y-%m-%d 10:00:00")
        rec = {"batch_id": sid, "type": "OUTBOUND", "quantity": stock,
               "operate_time": ot, "from_user": "4", "to_user": "5",
               "location": "上饶物流园→哈尔滨哈达市场",
               "remark": "绿丰批发发往哈尔滨鲜达商超（%s）" % crop}
        p, h = seal(rec, prev)
        sql.append("INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, remark, operate_time, prev_hash, record_hash) VALUES (%s,4,5,'OUTBOUND',%s,%s,%s,%s,%s,%s);"
                   % (sid, stock, esc(rec["location"]), esc(rec["remark"]), esc(ot), esc(p), esc(h)))

    # ---------- 5. 上架/库存一致性 ----------
    sql.append("-- 5. 已售罄不下架可被下单；种植中不挂“在售”")
    sql.append("UPDATE crop_batch SET on_sale = 0, stock = 0 WHERE status = 'SOLD' AND deleted = 0;")
    sql.append("UPDATE crop_batch SET on_sale = 0 WHERE status = 'PLANTING' AND deleted = 0;")

    # ---------- 6. 手机号规范化 ----------
    sql.append("-- 6. 手机号改成真实号段（原为 13800000000 / 123321 这类占位号）")
    phones = {"admin": "13804510001", "farmer01": "13907931001", "farmer02": "13907931002",
              "farmer03": "13907931003", "dealer01": "13707931001", "dealer02": "13707931002",
              "dealer03": "13707931003"}
    for u, p in phones.items():
        sql.append("UPDATE sys_user SET phone = '%s' WHERE username = '%s';" % (p, u))

    # ---------- 7. 投诉类型与回复 ----------
    sql.append("-- 7. 投诉类型统一为英文枚举，修正答非所问的回复")
    sql.append("UPDATE complaint SET type = 'QUALITY' WHERE type = '品质问题';")
    sql.append("UPDATE complaint SET type = 'OTHER' WHERE type = '其他';")
    sql.append("UPDATE complaint SET reply = '本批次为大棚种植，10-06 至 12-02 共 6 条农事记录已在溯源页公开，可在流转节点查看。' WHERE id = 11;")
    sql.append("UPDATE complaint SET reply = '已核实为储运磕碰造成表皮轻微淤伤，不影响食用，已按订单全额退款。' WHERE id = 13;")
    sql.append("UPDATE complaint SET reply = '已核实为运输时长超 48 小时导致失水，已全额退款，该线路后续改为次日达。' WHERE id = 7;")

    sql.append("COMMIT;")

    sql.append("-- 修复后自检")
    sql.append("select '批次' k, count(*) v from crop_batch where deleted=0;")
    sql.append("select '农户' k, count(distinct farmer_id) v from crop_batch where deleted=0;")
    sql.append("select '可查溯源码' k, count(*) v from crop_batch where deleted=0 and trace_code is not null and trace_code<>'';")
    sql.append("select '检测报告' k, count(*) v from detection_report;")
    sql.append("select '上链流转' k, count(*) v from trace_record;")
    sql.append("select '农事日志' k, count(*) v from farming_log;")
    sql.append("select '待处理投诉' k, count(*) v from complaint where status='PENDING';")
    sql.append("select '投诉总数' k, count(*) v from complaint;")
    return "\n".join(sql) + "\n"


def main():
    sql = build_sql()
    path = os.path.join(tempfile.gettempdir(), "fix_20261215.sql")
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(sql)
    print("SQL 已生成:", path, len(sql), "字符")
    if "--dry-run" in sys.argv:
        print(sql)
        return
    remote = "/tmp/fix_20261215.sql"
    subprocess.run(["scp", "-i", KEY, "-o", "StrictHostKeyChecking=no", path, HOST + ":" + remote], check=True)
    out = subprocess.run(["ssh", "-i", KEY, "-o", "StrictHostKeyChecking=no", HOST,
                          'mysql -unongye -p"$(cat /tmp/p)" ' + DB + ' --default-character-set=utf8mb4 < ' + remote],
                         capture_output=True)
    print(out.stdout.decode("utf-8", "ignore"))
    if out.returncode != 0:
        print("STDERR:", out.stderr.decode("utf-8", "ignore"))
        sys.exit(1)


if __name__ == "__main__":
    main()
