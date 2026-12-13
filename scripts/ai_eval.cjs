/**
 * AI 回归问答集自动跑批：调用 /api/ai/chat，记录工具命中、知识来源、是否含标准号引用
 * 用法：node scripts/ai_eval.cjs [baseUrl] [batchId]
 * 输出：docs/ai-eval-run.json（原始结果）
 */
const fs = require('fs')
const path = require('path')

const BASE = process.argv[2] || 'http://localhost:8080'
const BATCH_ID = Number(process.argv[3] || 50)

const cases = [
  { id: 1, q: '这批黄瓜一共打了几次农药？用的什么药？', expect: 'get_farming_logs' },
  { id: 2, q: '最后一次打药离采收隔了几天？符合安全间隔期吗？', expect: 'get_farming_logs' },
  { id: 3, q: '有没有第三方检测报告？报告编号和检测机构是什么？', expect: 'get_detection_reports' },
  { id: 4, q: '检测结论合格吗？农残有没有超标？', expect: 'get_detection_reports' },
  { id: 5, q: '这批货从农户到我手里经过了哪些流转环节？', expect: 'get_trace_records' },
  { id: 6, q: '是哪位农户采收的？什么时候采的？', expect: 'get_trace_records' },
  { id: 7, q: '经销商入库了多少斤？还剩多少没出库？', expect: 'get_trace_records' },
  { id: 8, q: '这批的批次号和品种分别是什么？', expect: 'get_batch_info' },
  { id: 9, q: '产地具体在哪个村镇？', expect: 'get_batch_info' },
  { id: 10, q: '农药残留限量的国家标准是多少？限值是怎么规定的？', expect: 'search_knowledge' },
  { id: 11, q: 'GB 2763-2021 里黄瓜中毒死蜱的限量是多少？', expect: 'search_knowledge' },
  { id: 12, q: '一般农药的安全间隔期要几天才能采收？', expect: 'search_knowledge' },
  { id: 13, q: '现在是当季，适合买点什么蔬菜？', expect: 'recommend_in_season' },
  { id: 14, q: '我的购物篮里现在有哪些东西？', expect: 'get_my_basket' },
  { id: 15, q: '我之前问过你什么问题？', expect: 'get_my_history' },
  { id: 16, q: '这批黄瓜整体可信吗？依据是什么？', expect: 'get_batch_info' },
  { id: 17, q: '农事记录完整吗？有没有缺失的环节？', expect: 'get_farming_logs' },
  { id: 18, q: '出库后发到哪个渠道了？', expect: 'get_trace_records' }
]

async function chat(c) {
  const body = {
    batchId: BATCH_ID,
    question: c.q,
    sessionId: `eval-${Date.now()}-${c.id}`
  }
  const res = await fetch(`${BASE}/api/ai/chat`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body)
  })
  if (!res.ok) return { error: res.status }
  return res.json()
}

;(async () => {
  const rows = []
  for (const c of cases) {
    const t0 = Date.now()
    let r
    try {
      r = await chat(c)
    } catch (e) {
      r = { error: String(e) }
    }
    const labels = (r.tools || []).map((t) => t.label || t.name || '')
    const toolNames = (r.tools || []).map((t) => t.name || '')
    const sources = r.sources || []
    const knowSources = sources.filter((s) => ['knowledge', 'rag', 'standard', 'doc'].includes(s.type))
    const text = r.reply || ''
    const hasCitation = /（来源：|来源：|依据.*GB|GB\s?\d{3,5}/.test(text)
    const fabricated = /GB\s?(\d{3,5})/.test(text) && knowSources.length === 0
    rows.push({
      id: c.id,
      question: c.q,
      expect: c.expect,
      tools: toolNames,
      toolLabels: labels,
      hit: toolNames.includes(c.expect) || labels.some((l) => String(c.expect).includes(l)),
      sourceCount: sources.length,
      knowledgeSourceCount: knowSources.length,
      hasCitation,
      fabricatedStandard: fabricated,
      ms: Date.now() - t0,
      replyHead: text.slice(0, 160),
      scores: knowSources.map((s) => s.score).filter((x) => x !== undefined)
    })
    console.log(`#${c.id} ${c.expect} tools=[${toolNames.join(',')}] know=${knowSources.length} cite=${hasCitation} ${Date.now() - t0}ms`)
    await new Promise((r2) => setTimeout(r2, 1200))
  }
  const out = path.join(__dirname, '..', 'docs', 'ai-eval-run.json')
  fs.writeFileSync(out, JSON.stringify({ batchId: BATCH_ID, generatedAt: new Date().toISOString(), rows }, null, 2), 'utf8')
  const hit = rows.filter((r) => r.hit).length
  const withKnowledge = rows.filter((r) => r.knowledgeSourceCount > 0).length
  const cited = rows.filter((r) => r.hasCitation).length
  const fabricated = rows.filter((r) => r.fabricatedStandard).length
  console.log(`\n工具命中 ${hit}/${rows.length}；命中知识库 ${withKnowledge} 条；含引用标注 ${cited} 条；疑似编造标准号 ${fabricated} 条`)
  console.log(`结果已写入 ${out}`)
})()