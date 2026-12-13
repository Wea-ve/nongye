<template>
  <div class="codes">
    <header class="cd-header">
      <div class="cd-brand">
        <img class="cd-logo" src="../../assets/logo-icon.svg" alt="安溯·知源" />
        <span>安溯·知源</span>
        <span class="cd-sub">溯源码查询中心</span>
      </div>
      <nav class="cd-nav">
        <a href="/app/consumer/home">信任者首页</a>
        <a href="/app/complaint/query">投诉查询</a>
        <a href="/app/login">管理入口</a>
      </nav>
    </header>

    <section class="cd-hero">
      <h1>输入溯源码，查这一批的全部来历</h1>
      <p>溯源码由农户完成采收登记时自动生成，一码一批。扫码或输码即可看到种植、农事、检测与流通全链路，无需登录。</p>
      <div class="cd-search">
        <el-input v-model="keyword" size="large" placeholder="如 TZ202603001001 或 TZA3F91C4D2B7E" clearable @keyup.enter="doSearch">
          <template #prefix>🔖</template>
        </el-input>
        <el-button size="large" type="primary" @click="doSearch">查询溯源</el-button>
      </div>
      <div class="cd-hint">共 {{ all.length }} 个溯源码 · 点下方卡片可直接查看</div>
    </section>

    <section class="cd-body" v-loading="loading">
      <div v-if="!list.length" class="cd-empty">
        {{ all.length ? '没有匹配的溯源码，换个关键词试试' : '暂无溯源码，请先在农户端完成采收登记' }}
      </div>
      <div class="cd-grid">
        <article v-for="b in list" :key="b.traceCode" class="cd-card">
          <div class="cd-qr" @click="open(b)">
            <img :src="`/qrcode?code=${b.traceCode}`" :alt="b.traceCode" />
          </div>
          <div class="cd-info">
            <div class="cd-crop">{{ b.cropName }}<span v-if="b.variety" class="cd-variety">{{ b.variety }}</span></div>
            <div class="cd-code">{{ b.traceCode }}</div>
            <div class="cd-meta">
              <span>👨‍🌾 {{ b.farmerName || '-' }}</span>
              <span>📦 {{ b.batchNo || '-' }}</span>
            </div>
            <div class="cd-meta">
              <span>🗓 {{ b.actualHarvestDate || '-' }}</span>
              <el-tag size="small" :type="statusType(b.status)">{{ statusText(b.status) }}</el-tag>
            </div>
            <div class="cd-actions">
              <el-button size="small" type="primary" @click="open(b)">查看溯源</el-button>
              <el-button size="small" @click="copy(b)">复制链接</el-button>
            </div>
          </div>
        </article>
      </div>
    </section>

    <footer class="cd-foot">二维码由农户采收时生成，指向 /trace/溯源码，手机扫码可直接打开</footer>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import http from '../../api/http'

interface CodeItem {
  traceCode: string
  batchNo?: string
  cropName?: string
  variety?: string
  farmerName?: string
  landLocation?: string
  status?: string
  actualHarvestDate?: string
  harvestWeight?: number
}

const router = useRouter()
const all = ref<CodeItem[]>([])
const keyword = ref<string>('')
const loading = ref<boolean>(false)

const list = computed<CodeItem[]>(() => {
  const kw = keyword.value.trim().toLowerCase()
  if (!kw) return all.value
  return all.value.filter(b =>
    [b.traceCode, b.batchNo, b.cropName, b.variety, b.farmerName]
      .filter(Boolean)
      .some(v => String(v).toLowerCase().includes(kw))
  )
})

function statusText(s?: string): string {
  return s === 'HARVESTED' ? '已采收' : s === 'SOLD' ? '已售罄' : '种植中'
}
function statusType(s?: string): 'primary' | 'info' | 'warning' {
  return s === 'HARVESTED' ? 'primary' : s === 'SOLD' ? 'info' : 'warning'
}

function open(b: CodeItem): void {
  router.push(`/trace/${b.traceCode}`)
}

async function copy(b: CodeItem): Promise<void> {
  const link = `${location.origin}/trace/${b.traceCode}`
  try {
    await navigator.clipboard.writeText(link)
    ElMessage.success('链接已复制：' + link)
  } catch {
    ElMessage.warning('复制失败，请手动复制：' + link)
  }
}

function doSearch(): void {
  const kw = keyword.value.trim()
  if (!kw) return
  const hit = all.value.find(b => b.traceCode.toLowerCase() === kw.toLowerCase())
  if (hit) {
    open(hit)
    return
  }
  if (/^TZ/i.test(kw) && kw.length > 8) {
    router.push(`/trace/${kw}`)
  }
}

onMounted(async () => {
  loading.value = true
  try {
    all.value = await http.get<CodeItem[]>('/api/public/trace-codes')
  } catch { /* 拦截器已提示 */ } finally { loading.value = false }
})
</script>

<style scoped>
.codes { min-height: 100vh; background: #f4f8f4; }

/* 顶栏 */
.cd-header {
  display: flex; align-items: center; justify-content: space-between;
  padding: 0 32px; height: 58px;
  background: rgba(255, 255, 255, .95); box-shadow: 0 1px 8px rgba(31, 66, 39, .08);
  position: sticky; top: 0; z-index: 10;
}
.cd-brand { display: flex; align-items: center; gap: 8px; font-size: 17px; font-weight: 700; color: #1b5e20; letter-spacing: 1px; }
.cd-logo { width: 24px; height: 24px; }
.cd-sub { font-size: 13px; font-weight: 500; color: #6b8a72; letter-spacing: 0; padding-left: 8px; border-left: 1px solid #dbe7dd; }
.cd-nav { display: flex; gap: 20px; }
.cd-nav a { font-size: 13.5px; color: #4a6352; text-decoration: none; }
.cd-nav a:hover { color: #1b5e20; }

/* 顶部查询区 */
.cd-hero { max-width: 1320px; margin: 0 auto; padding: 44px 32px 8px; text-align: center; }
.cd-hero h1 { margin: 0 0 10px; font-size: 30px; color: #1b5e20; letter-spacing: 1px; }
.cd-hero p { margin: 0 auto 24px; max-width: 680px; font-size: 14px; line-height: 1.8; color: #5d7a66; }
.cd-search { display: flex; gap: 12px; max-width: 620px; margin: 0 auto; }
.cd-hint { margin-top: 14px; font-size: 12.5px; color: #8ba394; }

/* 码卡片 */
.cd-body { max-width: 1320px; margin: 0 auto; padding: 20px 32px 40px; }
.cd-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(320px, 1fr)); gap: 18px; }
.cd-card {
  display: flex; gap: 16px; padding: 18px;
  background: #fff; border-radius: 14px; border: 1px solid #e6efe7;
  box-shadow: 0 2px 10px rgba(31, 66, 39, .05);
  transition: all .18s ease;
}
.cd-card:hover { transform: translateY(-2px); box-shadow: 0 8px 20px rgba(31, 66, 39, .1); }
.cd-qr { flex: 0 0 96px; cursor: pointer; }
.cd-qr img { width: 96px; height: 96px; border-radius: 8px; border: 1px solid #eef4ef; background: #fff; }
.cd-info { flex: 1; min-width: 0; }
.cd-crop { font-size: 16px; font-weight: 700; color: #23422a; }
.cd-variety { margin-left: 6px; font-size: 12px; font-weight: 500; color: #2e7d32; background: #e8f5e9; padding: 1px 7px; border-radius: 10px; }
.cd-code { margin: 4px 0 8px; font-family: Consolas, Menlo, monospace; font-size: 13px; color: #1e88e5; letter-spacing: .3px; word-break: break-all; }
.cd-meta { display: flex; align-items: center; gap: 10px; font-size: 12.5px; color: #6b8272; margin-bottom: 5px; flex-wrap: nowrap; }
.cd-meta > span { white-space: nowrap; overflow: hidden; text-overflow: ellipsis; min-width: 0; }
.cd-meta > span:first-child { flex: 0 1 auto; }
.cd-meta > span:nth-child(2) { flex: 0 0 auto; }
.cd-actions { margin-top: 10px; display: flex; gap: 8px; }

.cd-empty { padding: 60px 0; text-align: center; color: #9aab9d; font-size: 14px; }
.cd-foot { padding: 0 32px 40px; text-align: center; font-size: 12px; color: #a3b3a6; }

@media (max-width: 768px) {
  .cd-header { padding: 0 14px; }
  .cd-nav { display: none; }
  .cd-hero { padding: 28px 14px 8px; }
  .cd-hero h1 { font-size: 21px; }
  .cd-search { flex-direction: column; }
  .cd-body { padding: 16px 14px 30px; }
  .cd-grid { grid-template-columns: 1fr; }
}
</style>