/**
 * 生成 sql/seed_demo.sql（国赛演示种子数据）
 * 运行：node scripts/gen_seed_demo.cjs
 * 特点：40+ 批次横跨 2026-09 ~ 2026-12、7 位真实姓名农户、每批 3~6 条农事 / 1~2 份检测、含违规与投诉样本
 */
const fs = require('fs')
const path = require('path')

const TODAY = new Date('2026-12-13T00:00:00')
const addDays = (d, n) => {
  const x = new Date(d)
  x.setDate(x.getDate() + n)
  return x
}
const fmtD = (d) => d.toISOString().slice(0, 10)
const fmtDT = (d, hh, mm) => `${fmtD(d)} ${String(hh).padStart(2, '0')}:${String(mm).padStart(2, '0')}:00`
const pad = (n, w = 3) => String(n).padStart(w, '0')

const farmers = [
  { username: 'wangchunmei', name: '汪春梅', loc: '江西省上饶市铅山县汪二镇' },
  { username: 'chenzhiqiang', name: '陈志强', loc: '江西省上饶市婺源县紫阳镇' },
  { username: 'liuhaitao', name: '刘海涛', loc: '江西省上饶市鄱阳县鄱阳镇' },
  { username: 'zhouguifang', name: '周桂芳', loc: '江西省上饶市广信区皂头镇' },
  { username: 'farmer01', name: '张建国', loc: '江西省上饶市信州区沙溪镇' },
  { username: 'farmer02', name: '李秀兰', loc: '江西省上饶市玉山县樟村镇' },
  { username: 'farmer03', name: '王志远', loc: '江西省上饶市弋阳县圭峰镇' }
]

const crops = [
  { name: '黄瓜', variety: '津优35号', days: 65, price: 4.2 },
  { name: '西红柿', variety: '粉冠一号', days: 95, price: 5.6 },
  { name: '辣椒', variety: '螺丝椒', days: 80, price: 6.8 },
  { name: '茄子', variety: '紫长茄', days: 85, price: 4.8 },
  { name: '南瓜', variety: '南冠一号', days: 90, price: 3.2 },
  { name: '玉米', variety: '甜糯208', days: 75, price: 3.8 },
  { name: '豇豆', variety: '之豇28-2', days: 60, price: 7.5 },
  { name: '小白菜', variety: '上海青', days: 35, price: 3.0 },
  { name: '红薯', variety: '烟薯25', days: 110, price: 5.2 },
  { name: '北瓜', variety: '北瓜一号', days: 88, price: 2.9 }
]

const dealers = ['dealer01', 'dealer02', 'dealer03', 'xiaotian']
const markets = ['南昌盒马鲜生（红谷滩店）', '上饶步步高超市（万达店）', '杭州鲜丰水果批发行', '鹰潭永辉超市（月湖店）']

const lines = []
const q = (s) => (s === null || s === undefined ? 'NULL' : `'${String(s).replace(/'/g, "''")}'`)

lines.push('-- =============================================')
lines.push('-- 安溯·知源 VeriTrace 演示种子数据（国赛评审用）')
lines.push('-- 数据库：nongyeplus')
lines.push('-- 说明：脚本以 batch_no 前缀 BATCH2026D 标识演示批次，可重复执行（先清理再写入）')
lines.push('--       溯源记录的哈希列留空，执行后在「管理端-溯源查询」点“补链”或调用')
lines.push('--       POST /api/admin/trace/chain-backfill?batchId=xx 由服务端统一上链')
lines.push('-- =============================================')
lines.push('')
lines.push('USE nongyeplus;')
lines.push('SET NAMES utf8mb4;')
lines.push('')

// 1. 农户账号（密码与 farmer01 相同，均为 123456）
lines.push('-- ---------- 1. 农户账号 ----------')
for (const f of farmers.filter((x) => !x.username.startsWith('farmer0'))) {
  lines.push(
    `INSERT INTO sys_user (username, password, real_name, role, phone, address, status, deleted)
SELECT ${q(f.username)}, password, ${q(f.name)}, 'farmer', '139${pad(farmers.indexOf(f) + 7930001, 8)}', ${q(f.loc)}, 1, 0
FROM sys_user WHERE username = 'farmer01'
ON DUPLICATE KEY UPDATE real_name = VALUES(real_name), address = VALUES(address);`
  )
}
lines.push('')

// 2. 清理旧演示数据
lines.push('-- ---------- 2. 清理旧演示数据（只删演示批次） ----------')
lines.push(`DELETE fl FROM farming_log fl JOIN crop_batch b ON fl.batch_id = b.id WHERE b.batch_no LIKE 'BATCH2026D%';`)
lines.push(`DELETE dr FROM detection_report dr JOIN crop_batch b ON dr.batch_id = b.id WHERE b.batch_no LIKE 'BATCH2026D%';`)
lines.push(`DELETE tr FROM trace_record tr JOIN crop_batch b ON tr.batch_id = b.id WHERE b.batch_no LIKE 'BATCH2026D%';`)
lines.push(`DELETE sl FROM scan_log sl JOIN crop_batch b ON sl.batch_id = b.id WHERE b.batch_no LIKE 'BATCH2026D%';`)
lines.push(`DELETE FROM complaint WHERE query_code LIKE 'QC26D%';`)
lines.push(`DELETE FROM crop_batch WHERE batch_no LIKE 'BATCH2026D%';`)
lines.push('')

// 3. 批次
const batches = []
const TOTAL = 42
for (let i = 0; i < TOTAL; i++) {
  const farmer = farmers[i % farmers.length]
  const crop = crops[i % crops.length]
  // 前 32 批：采收日从 2026-09-08 起每 3 天一批，覆盖 9~12 月；后 10 批：仍在种植中
  let plant
  let harvest
  if (i < 32) {
    harvest = addDays(new Date('2026-09-08T00:00:00'), Math.round(i * 3))
    plant = addDays(harvest, -crop.days)
  } else {
    plant = addDays(TODAY, -(12 + (i - 32) * 7))
    harvest = addDays(plant, crop.days)
  }
  const weight = 800 + (i % 6) * 150
  let status = 'PLANTING'
  if (harvest <= TODAY) status = addDays(harvest, 18) <= TODAY ? 'SOLD' : 'HARVESTED'
  batches.push({
    no: `BATCH2026D${pad(i + 1)}`,
    farmer,
    crop,
    plant,
    harvest,
    weight,
    status,
    code: `TZ26D${pad(100001 + i * 137, 6)}`,
    idx: i
  })
}

lines.push('-- ---------- 3. 批次（42 批，2026-09 ~ 2026-12，覆盖种植中/已采收/已售罄） ----------')
for (const b of batches) {
  lines.push(
    `INSERT IGNORE INTO crop_batch (batch_no, farmer_id, crop_name, variety, land_location, plant_date, expect_harvest_date, actual_harvest_date, harvest_weight, status, trace_code, qr_code_path, deleted, on_sale, price, stock, subscribe_open, promise_summary)
SELECT ${q(b.no)}, u.id, ${q(b.crop.name)}, ${q(b.crop.variety)}, ${q(b.farmer.loc)}, '${fmtD(b.plant)}', '${fmtD(b.harvest)}',
       ${b.status === 'PLANTING' ? 'NULL' : `'${fmtD(b.harvest)}'`}, ${b.status === 'PLANTING' ? 'NULL' : b.weight.toFixed(2)},
       ${q(b.status)}, ${q(b.status === 'PLANTING' ? null : b.code)}, NULL, 0, 1, ${(b.crop.price).toFixed(2)}, ${b.weight.toFixed(2)}, 1,
       '不使用违禁农药，采前 7 天停药，批次信息真实可查'
FROM sys_user u WHERE u.username = ${q(b.farmer.username)};`
  )
}
lines.push('')

// 4. 农事记录
lines.push('-- ---------- 4. 农事记录（每批 3~6 条，含 4 个违规打药样本） ----------')
const logRows = []
for (const b of batches) {
  const rows = []
  const push = (type, date, material, dosage, content) => {
    if (date > TODAY) return
    rows.push({ type, date, material, dosage, content })
  }
  push('SOWING', b.plant, '种子', null, `整地后播种${b.crop.name}，行距 40cm，播前用温水浸种`)
  push('FERTILIZE', addDays(b.plant, 25), '腐熟菜籽饼肥', '40kg/亩', '开沟施入有机肥，覆土浇水')
  const risky = b.idx % 11 === 0
  push(
    'PESTICIDE',
    risky ? addDays(b.harvest, -4) : addDays(b.harvest, -18),
    '苦参碱水剂（生物农药）',
    risky ? '30ml/桶' : '20ml/桶',
    risky ? '发现蚜虫点片发生，临时补喷一次' : '按标签剂量喷雾防治蚜虫，注意采收前安全间隔期'
  )
  push('IRRIGATE', addDays(b.plant, 40), null, null, '滴灌 1.5 小时，田间持水量约 70%')
  if (b.crop.days > 60) push('WEED', addDays(b.plant, 55), null, null, '人工除草，未使用除草剂')
  if (b.status !== 'PLANTING') push('HARVEST', b.harvest, null, null, `采收${b.weight}斤，分拣装筐，当日送经销商`)
  else push('IRRIGATE', addDays(b.plant, 70), null, null, '滴灌 1 小时，追施高钾水溶肥')
  logRows.push({ no: b.no, rows })
}
for (const g of logRows) {
  for (const r of g.rows) {
    lines.push(
      `INSERT INTO farming_log (batch_id, log_type, log_date, material, dosage, content)
SELECT id, ${q(r.type)}, '${fmtD(r.date)}', ${q(r.material)}, ${q(r.dosage)}, ${q(r.content)} FROM crop_batch WHERE batch_no = ${q(g.no)};`
    )
  }
}
lines.push('')

// 5. 检测报告
lines.push('-- ---------- 5. 检测报告（已采收批次各 1~2 份，含 3 份不合格样本） ----------')
const institutions = ['江西省农产品质量安全检测中心', '上饶市食品药品检验检测中心', '谱尼测试集团（南昌）']
for (const b of batches) {
  if (b.status === 'PLANTING') continue
  const unqualified = b.idx % 14 === 0
  const date = addDays(b.harvest, 2)
  lines.push(
    `INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D${pad(b.idx + 1)}A', ${q(institutions[b.idx % 3])}, NULL, '${fmtD(date)}', ${q(unqualified ? '不合格' : '合格')}
FROM crop_batch WHERE batch_no = ${q(b.no)};`
  )
  if (b.status === 'SOLD' && b.idx % 4 === 0) {
    lines.push(
      `INSERT INTO detection_report (batch_id, report_no, institution, report_url, report_date, result)
SELECT id, 'JC2026D${pad(b.idx + 1)}B', '谱尼测试集团（南昌）', NULL, '${fmtD(addDays(b.harvest, 6))}', '合格'
FROM crop_batch WHERE batch_no = ${q(b.no)};`
    )
  }
}
lines.push('')

// 6. 流转记录（哈希留空，稍后由服务端补链）
lines.push('-- ---------- 6. 流转记录（采收 → 入库 → 出库，哈希列留空待补链） ----------')
for (const b of batches) {
  if (b.status === 'PLANTING') continue
  lines.push(
    `INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, u.id, NULL, 'HARVEST', ${b.weight.toFixed(2)}, ${q(b.farmer.loc)}, '${fmtDT(b.harvest, 8, 30)}', '农户采收'
FROM crop_batch b JOIN sys_user u ON u.username = ${q(b.farmer.username)} WHERE b.batch_no = ${q(b.no)};`
  )
  const dealer = dealers[b.idx % dealers.length]
  lines.push(
    `INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, f.id, d.id, 'INBOUND', ${b.weight.toFixed(2)}, COALESCE(d.address, '上饶市农产品批发市场'), '${fmtDT(addDays(b.harvest, 1), 9, 10)}', '经销商收货入库'
FROM crop_batch b
JOIN sys_user f ON f.username = ${q(b.farmer.username)}
JOIN sys_user d ON d.username = ${q(dealer)}
WHERE b.batch_no = ${q(b.no)};`
  )
  if (b.status === 'SOLD') {
    lines.push(
      `INSERT INTO trace_record (batch_id, from_user, to_user, type, quantity, location, operate_time, remark)
SELECT b.id, d.id, NULL, 'OUTBOUND', ${(b.weight * 0.6).toFixed(2)}, '上饶市农产品批发市场', '${fmtDT(addDays(b.harvest, 4), 6, 40)}', ${q('发往：' + markets[b.idx % markets.length])}
FROM crop_batch b JOIN sys_user d ON d.username = ${q(dealer)} WHERE b.batch_no = ${q(b.no)};`
    )
  }
}
lines.push('')

// 7. 消费者扫码日志（近 14 天，供大屏扫码趋势图）
lines.push('-- ---------- 7. 扫码日志（近 14 天，供大屏趋势与热力） ----------')
const soldBatches = batches.filter((b) => b.status !== 'PLANTING')
for (let d = 13; d >= 0; d--) {
  const day = addDays(TODAY, -d)
  const count = 6 + ((d * 7) % 19)
  for (let k = 0; k < count; k++) {
    const b = soldBatches[(d * 5 + k * 3) % soldBatches.length]
    const hh = 8 + ((k * 3) % 13)
    lines.push(
      `INSERT INTO scan_log (batch_id, trace_code, ip, user_agent, scan_time, scene)
SELECT id, trace_code, '223.104.${(k * 7) % 255}.${(d * 11) % 255}', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0', '${fmtDT(day, hh, (k * 13) % 60)}', ${q(k % 3 === 0 ? 'PACKAGE' : 'LINK')}
FROM crop_batch WHERE batch_no = ${q(b.no)};`
    )
  }
}
lines.push('')

// 8. 投诉工单
lines.push('-- ---------- 8. 投诉工单（14 条：已关闭 / 处理中 / 待处理含超时） ----------')
const complaintSeeds = [
  { type: 'QUALITY', content: '黄瓜到家第二天就发软流水，怀疑不是当天采收的。', status: 'CLOSED', daysAgo: 26, sla: 24 },
  { type: 'WEIGHT', content: '标注 5 斤净重，实际称重只有 4.3 斤。', status: 'CLOSED', daysAgo: 22, sla: 24 },
  { type: 'FAKE', content: '扫出来的产地和包装箱上印的不一致，希望核实。', status: 'CLOSED', daysAgo: 19, sla: 24 },
  { type: 'QUALITY', content: '西红柿有个别腐烂，希望加强分拣。', status: 'CLOSED', daysAgo: 15, sla: 24 },
  { type: 'OTHER', content: '想问一下这批辣椒是不是大棚种植的？', status: 'CLOSED', daysAgo: 11, sla: 48 },
  { type: 'WEIGHT', content: '两箱重量差得比较多，麻烦看一下称重记录。', status: 'CLOSED', daysAgo: 9, sla: 24 },
  { type: 'QUALITY', content: '红薯表皮有黑斑，不确定是否影响食用。', status: 'PROCESSING', daysAgo: 5, sla: 24 },
  { type: 'FAKE', content: '溯源页显示检测合格，但包装上没有检测报告编号。', status: 'PROCESSING', daysAgo: 4, sla: 24 },
  { type: 'WEIGHT', content: '感觉比上次买的轻，能提供分拣称重照片吗？', status: 'PROCESSING', daysAgo: 3, sla: 48 },
  { type: 'OTHER', content: '希望增加采收日期的短信提醒。', status: 'PROCESSING', daysAgo: 2, sla: 48 },
  { type: 'QUALITY', content: '玉米煮后有异味，已拍照留存。', status: 'PENDING', daysAgo: 3, sla: 24, overdue: 1 },
  { type: 'FAKE', content: '同一个溯源码扫出来两个不同批次，怀疑重复使用。', status: 'PENDING', daysAgo: 2, sla: 24, overdue: 1 },
  { type: 'WEIGHT', content: '散装称重与标签不一致，请给出解释。', status: 'PENDING', daysAgo: 1, sla: 24 },
  { type: 'OTHER', content: '能不能按周配送？现在一次买太多吃不完。', status: 'PENDING', daysAgo: 0, sla: 48 }
]
complaintSeeds.forEach((c, i) => {
  const b = soldBatches[(i * 4) % soldBatches.length]
  const create = addDays(TODAY, -c.daysAgo)
  const firstReply = c.status === 'PENDING' ? null : addDays(create, 0)
  const reply = addDays(create, 1)
  const replyText =
    c.status === 'PENDING'
      ? null
      : c.type === 'QUALITY'
        ? '已核实为运输环节挤压导致，已按订单全额退款并加强装箱缓冲，感谢反馈。'
        : c.type === 'WEIGHT'
          ? '复查分拣称重记录，确认为称重误差 0.3 斤，已补发差额并校准电子秤。'
          : c.type === 'FAKE'
            ? '经核对为本批次换包装后未同步标签，已更正并在系统内重新绑定溯源码。'
            : '已记录建议，将在下个版本中加入采收提醒功能。'
  lines.push(
    `INSERT INTO complaint (batch_id, complainant, phone, query_code, type, content, images, status, reply, create_time, reply_time, sla_hours, first_reply_time, overdue)
SELECT id, ${q(['刘女士', '王先生', '陈同学', '黄女士', '周先生', '吴女士'][i % 6])}, '138${pad(6000000 + i * 137, 8)}', ${q('QC26D' + pad(i + 1, 11))},
       ${q(c.type)}, ${q(c.content)}, NULL, ${q(c.status)}, ${q(replyText)},
       '${fmtDT(create, 10, 5)}', ${replyText ? `'${fmtDT(reply, 15, 20)}'` : 'NULL'},
       ${c.sla}, ${firstReply ? `'${fmtDT(firstReply, 11, 40)}'` : 'NULL'}, ${c.overdue ? 1 : 0}
FROM crop_batch WHERE batch_no = ${q(b.no)};`
  )
})
lines.push('')
lines.push('-- 完成：42 批演示数据写入，可在管理端为各批次执行“补链”后演示哈希链校验')

const out = path.join(__dirname, '..', 'sql', 'seed_demo.sql')
fs.writeFileSync(out, lines.join('\n') + '\n', 'utf8')
console.log(`已生成 ${out}，共 ${lines.length} 行`)