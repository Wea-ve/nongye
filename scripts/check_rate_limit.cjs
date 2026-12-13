// 限流验证：同一 session 连发 15 次，第 11 次起应返回"提问太频繁"
const BASE = 'http://localhost:8080'
const sid = 'ratelimit-check-' + Date.now()

async function ask(i) {
  const res = await fetch(`${BASE}/api/ai/chat`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ batchId: 50, question: '这批黄瓜的批次号是什么？', sessionId: sid })
  })
  const j = await res.json()
  const blocked = (j.reply || '').includes('提问太频繁')
  console.log(`#${i} ${blocked ? '已限流' : '放行'} :: ${(j.reply || '').slice(0, 30)}`)
  return blocked
}

;(async () => {
  let blockedAt = 0
  for (let i = 1; i <= 15; i++) {
    const b = await ask(i)
    if (b && !blockedAt) blockedAt = i
  }
  console.log(blockedAt ? `首次被限流：第 ${blockedAt} 次（规则：每分钟 10 次）` : '未触发限流')
})()