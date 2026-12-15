#!/usr/bin/env node
/**
 * VeriTrace MCP Server（零依赖）
 * ------------------------------------------------------------------
 * 把「安溯·知源」的溯源数据能力通过 MCP 协议暴露给任意兼容的 AI 客户端
 * （Claude Desktop / Cline / 其他 MCP Host），使模型可以主动调用工具查询
 * 真实溯源数据，而不是仅依赖训练记忆作答。
 *
 * 传输方式：stdio + JSON-RPC 2.0（每行一个 JSON 对象）
 * 后端地址：环境变量 VERITRACE_BASE_URL，默认 http://localhost:8080
 *
 * 启动：node mcp/veritrace-mcp-server.cjs
 * 协议：initialize / tools/list / tools/call / ping
 */

const readline = require('node:readline')

const BASE_URL = (process.env.VERITRACE_BASE_URL || 'http://localhost:8080').replace(/\/+$/, '')
const PROTOCOL_VERSION = '2024-11-05'
const SERVER_INFO = { name: 'veritrace-mcp', version: '1.0.0' }

/** 对外暴露的工具清单 */
const TOOLS = [
  {
    name: 'query_trace',
    description:
      '按农产品溯源码查询批次完整溯源信息：批次基本信息、AI 可信指数（五维评分与逐项证据）、' +
      '农户事前承诺兑现情况、流转节点数与哈希链防篡改校验结果、检测报告结论。' +
      '当用户提供溯源码（形如 TZ26D105481）并询问该产品是否可信时优先调用。',
    inputSchema: {
      type: 'object',
      properties: {
        traceCode: { type: 'string', description: '溯源码，例如 TZ26D105481' }
      },
      required: ['traceCode']
    }
  },
  {
    name: 'ask_veritrace',
    description:
      '向「安溯·知源」AI 消费助手提问。助手会自动调用农事记录、检测报告、流转记录、' +
      '知识库检索等内部工具，并返回带引用依据的中文回答。适用于农残标准、安全间隔期、' +
      '储存建议、批次细节等问题。',
    inputSchema: {
      type: 'object',
      properties: {
        question: { type: 'string', description: '要提问的问题（中文）' },
        batchId: { type: 'number', description: '可选的批次内部 id，限定在该批次上下文内回答' },
        traceCode: {
          type: 'string',
          description: '可选的溯源码；若未提供 batchId，则先按溯源码解析出批次再提问'
        }
      },
      required: ['question']
    }
  }
]

/** 统一输出一行 JSON-RPC 响应 */
function send(payload) {
  process.stdout.write(JSON.stringify(payload) + '\n')
}

function textResult(text) {
  return { content: [{ type: 'text', text }] }
}

/** 安全读取字段，缺失时返回占位符 */
function pick(obj, key, fallback = '未登记') {
  const v = obj ? obj[key] : undefined
  return v === null || v === undefined || v === '' ? fallback : String(v)
}

/** 农户承诺兑现：按判定结果输出可读条目，不暴露农户手机号等隐私字段 */
function promiseSummary(promise) {
  const judgments = promise && Array.isArray(promise.judgments) ? promise.judgments : []
  if (!judgments.length) return ''
  const typeMap = { FRESH: '新鲜度承诺', HARVEST_DATE: '采收期承诺', QUALITY: '品质承诺' }
  const judgeMap = { FULFILLED: '已兑现', VIOLATED: '未兑现', BROKEN: '未兑现', PENDING: '待判定' }
  return judgments
    .map((j) => {
      const type = typeMap[(j.promise && j.promise.promiseType) || ''] || '承诺'
      const verdict = judgeMap[j.judgment] || j.judgment || '待判定'
      return `- ${type}：${verdict}${j.remark ? `（${j.remark}）` : ''}`
    })
    .join('\n')
}

/** 把溯源接口返回压缩成适合模型阅读的摘要文本 */
function summarizeTrace(data) {
  const batch = data.batch || {}
  const trust = data.trust || {}
  const chain = data.chain || {}
  const promise = data.promise
  const reports = Array.isArray(data.reports) ? data.reports : []
  const records = Array.isArray(data.records) ? data.records : []
  const logs = Array.isArray(data.logs) ? data.logs : []

  const lines = []
  lines.push(`【批次】${pick(batch, 'batchNo')} · ${pick(batch, 'cropName')} · ${pick(batch, 'variety')}`)
  lines.push(`产地：${pick(batch, 'landLocation')}；农户：${pick(batch, 'farmerName')}`)
  lines.push(`播种：${pick(batch, 'plantDate')}；采收：${pick(batch, 'actualHarvestDate')}；采收重量：${pick(batch, 'harvestWeight')} 斤`)

  lines.push('')
  lines.push(`【AI 可信指数】${pick(trust, 'score', '-')}/100 · ${pick(trust, 'level', '-')} · ${pick(trust, 'verdict', '-')}`)
  if (Array.isArray(trust.items)) {
    for (const item of trust.items) {
      lines.push(`- ${pick(item, 'label')}：${pick(item, 'score', '0')}/${pick(item, 'max', '-')} ${pick(item, 'detail', '')}`.trim())
    }
  }

  lines.push('')
  lines.push(`【检测报告】共 ${reports.length} 份`)
  for (const r of reports.slice(0, 3)) {
    lines.push(`- ${pick(r, 'reportNo')} · ${pick(r, 'institution')} · 结论：${pick(r, 'result')}`)
  }

  lines.push('')
  lines.push(`【流转】已上链 ${pick(data, 'nodeCount', records.length)} 个节点；农事记录 ${logs.length} 条`)
  const chainPassed = chain.valid === true || chain.passed === true || chain.ok === true
  lines.push(`哈希链防篡改校验：${chainPassed ? '通过，记录未被改动' : `异常（${pick(chain, 'message', '存在断点或未上链')}）`}`)

  const promiseText = promiseSummary(promise)
  if (promiseText) {
    lines.push('')
    lines.push('【农户承诺兑现】')
    lines.push(promiseText)
  }

  const decision = data.decision
  if (decision) {
    lines.push('')
    lines.push(`【购买决策翻译】${pick(decision, 'verdict', '')} ${pick(decision, 'advice', '')}`.trim())
  }
  return lines.join('\n')
}

/** 执行工具调用，返回文本 */
async function callTool(name, args) {
  if (name === 'query_trace') {
    const code = String(args.traceCode || '').trim()
    if (!code) throw new Error('缺少 traceCode 参数')
    const resp = await fetch(`${BASE_URL}/api/trace/${encodeURIComponent(code)}`)
    const body = await resp.json()
    if (body.code !== 0) throw new Error(body.msg || '溯源码无效或不存在')
    return summarizeTrace(body.data || {})
  }

  if (name === 'ask_veritrace') {
    const question = String(args.question || '').trim()
    if (!question) throw new Error('缺少 question 参数')

    let batchId = args.batchId
    // 只给了溯源码时，先解析出批次 id，让助手带上批次上下文作答
    if (!batchId && args.traceCode) {
      const tr = await fetch(`${BASE_URL}/api/trace/${encodeURIComponent(String(args.traceCode).trim())}`)
      const tb = await tr.json()
      if (tb.code === 0 && tb.data && tb.data.batch && tb.data.batch.id) {
        batchId = tb.data.batch.id
      }
    }

    const payload = {
      question,
      batchId,
      sessionId: `mcp-${Date.now()}`
    }
    const resp = await fetch(`${BASE_URL}/api/ai/chat`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload)
    })
    const body = await resp.json()
    if (!resp.ok) throw new Error(body.msg || `AI 接口异常（HTTP ${resp.status}）`)
    return String(body.reply || body.answer || 'AI 未返回内容')
  }

  throw new Error(`未知工具：${name}`)
}

/** 处理单条 JSON-RPC 消息 */
async function handleMessage(raw) {
  let msg
  try {
    msg = JSON.parse(raw)
  } catch {
    return send({ jsonrpc: '2.0', id: null, error: { code: -32700, message: 'Parse error' } })
  }
  const { id, method, params } = msg

  if (method === 'initialize') {
    return send({
      jsonrpc: '2.0',
      id,
      result: {
        protocolVersion: PROTOCOL_VERSION,
        capabilities: { tools: {} },
        serverInfo: SERVER_INFO
      }
    })
  }
  // 客户端初始化完成通知，无需响应
  if (method === 'notifications/initialized' || method === 'initialized') return
  if (method === 'ping') return send({ jsonrpc: '2.0', id, result: {} })
  if (method === 'tools/list') return send({ jsonrpc: '2.0', id, result: { tools: TOOLS } })

  if (method === 'tools/call') {
    const name = params && params.name
    const args = (params && params.arguments) || {}
    try {
      const text = await callTool(name, args)
      return send({ jsonrpc: '2.0', id, result: textResult(text) })
    } catch (e) {
      return send({
        jsonrpc: '2.0',
        id,
        result: { content: [{ type: 'text', text: `调用失败：${e.message}` }], isError: true }
      })
    }
  }

  if (id !== undefined && id !== null) {
    send({ jsonrpc: '2.0', id, error: { code: -32601, message: `Method not found: ${method}` } })
  }
}

const rl = readline.createInterface({ input: process.stdin, crlfDelay: Infinity })
rl.on('line', (line) => {
  const trimmed = line.trim()
  if (!trimmed) return
  Promise.resolve(handleMessage(trimmed)).catch((e) => {
    // 兜底：任何未捕获异常都不能让进程静默退出
    process.stderr.write(`[veritrace-mcp] ${e.message}\n`)
  })
})
