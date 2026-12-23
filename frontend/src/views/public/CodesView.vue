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
      <div class="hero-text">
        <span class="hero-kicker">AI 可信溯源决策平台</span>
        <h1>输入溯源码，查这一批的全部来历</h1>
        <p>从田间到餐桌，种植、农事、检测与流通一链可溯，每一批都有据可查，无需登录。</p>
        <div class="cd-search">
          <el-input v-model="keyword" size="large" placeholder="如 TZ26D100001 或 TZA3F91C4D2B7E" clearable @keyup.enter="doSearch">
            <template #prefix><AppIcon name="bookmark" :size="15" /></template>
          </el-input>
          <el-button size="large" type="primary" @click="doSearch">查询溯源</el-button>
        </div>
        <div class="cd-hint">共 {{ all.length }} 个溯源码 · 点下方卡片可直接查看</div>
      </div>

      <!-- 右侧溯源码预览卡 -->
      <div class="hero-preview" v-if="preview" @click="open(preview)">
        <div class="preview-qr">
          <img :src="`/qrcode?code=${preview.traceCode}`" :alt="preview.traceCode" />
        </div>
        <div class="preview-info">
          <div class="preview-crop">{{ preview.cropName }}<span v-if="preview.variety" class="preview-variety">{{ preview.variety }}</span></div>
          <div class="preview-code">{{ preview.traceCode }}</div>
          <div class="preview-meta"><AppIcon name="farmer" :size="12" /> {{ preview.farmerName || '本地农户' }} · {{ preview.statusText }}</div>
        </div>
        <div class="preview-go">扫码/点击查看溯源 →</div>
      </div>
      <div class="hero-preview hero-preview--empty" v-else>
        <div class="preview-qr preview-qr--ph"><AppIcon name="sprout" :size="26" /></div>
        <div class="preview-info">
          <div class="preview-crop">等待批次建档</div>
          <div class="preview-meta">建档后自动生成溯源码</div>
        </div>
      </div>

      <!-- 作物剪影装饰 -->
      <svg class="hero-silhouette" viewBox="0 0 200 120" aria-hidden="true">
        <g fill="rgba(20,53,31,.10)">
          <path d="M30 118 V62 M30 78 Q18 70 14 58 Q26 60 30 70 Q34 60 46 58 Q42 70 30 78Z" />
          <path d="M70 118 V48 M70 66 Q56 56 52 42 Q66 46 70 58 Q74 46 88 42 Q84 56 70 66Z" />
          <path d="M110 118 V70 M110 84 Q100 78 96 66 Q108 68 110 78 Q112 68 124 66 Q120 78 110 84Z" />
          <path d="M150 118 V56 M150 74 Q138 66 134 52 Q148 56 150 68 Q152 56 166 52 Q162 66 150 74Z" />
        </g>
      </svg>
    </section>

    <section class="cd-body" v-loading="loading">
      <EmptyState v-if="!list.length" :description="all.length ? '没有匹配的溯源码，换个关键词试试' : '批次建档后会自动生成溯源码，可扫码或输入溯源码查询'" :title="all.length ? '未找到匹配溯源码' : '暂无溯源码'" icon="bookmark" large />
      <div class="cd-grid">
        <article v-for="b in list" :key="b.traceCode" class="cd-card">
          <div class="cd-qr" @click="open(b)">
            <img :src="`/qrcode?code=${b.traceCode}`" :alt="b.traceCode" />
          </div>
          <div class="cd-info">
            <div class="cd-crop">{{ b.cropName }}<span v-if="b.variety" class="cd-variety">{{ b.variety }}</span></div>
            <div class="cd-code">{{ b.traceCode }}</div>
            <div class="cd-meta">
              <span><AppIcon name="farmer" :size="12" /> {{ b.farmerName || '-' }}</span>
              <span><AppIcon name="box" :size="12" /> {{ b.batchNo || '-' }}</span>
            </div>
            <div class="cd-meta">
              <span><AppIcon name="clock" :size="12" /> {{ b.actualHarvestDate || '-' }}</span>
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

    <footer class="cd-foot">二维码随批次建档生成，指向 /trace/溯源码，手机扫码可直接打开</footer>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import http from '../../api/http'
import AppIcon from '../../components/AppIcon.vue'
import EmptyState from '../../components/EmptyState.vue'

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

/* 右侧预览卡：取第一条批次，附带状态文案 */
const preview = computed<CodeItem & { statusText?: string } | null>(() => {
  const first = all.value[0]
  if (!first) return null
  return { ...first, statusText: statusText(first.status) }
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
.codes { min-height: 100vh; background: var(--brand-bg); }

/* 顶栏 */
.cd-header {
  display: flex; align-items: center; justify-content: space-between;
  padding: 0 max(32px, calc((100vw - 1320px) / 2)); height: 58px;
  background: rgba(255, 255, 255, .95); box-shadow: 0 1px 8px rgba(31, 66, 39, .08);
  position: sticky; top: 0; z-index: 10;
}
.cd-brand { display: flex; align-items: center; gap: 8px; font-size: 17px; font-weight: 700; color: #1b5e20; letter-spacing: 1px; }
.cd-logo { width: 24px; height: 24px; }
.cd-sub { font-size: 13px; font-weight: 500; color: #6b8a72; letter-spacing: 0; padding-left: 8px; border-left: 1px solid #dbe7dd; }
.cd-nav { display: flex; gap: 20px; }
.cd-nav a { font-size: 13.5px; color: #4a6352; text-decoration: none; }
.cd-nav a:hover { color: #1b5e20; }

/* 顶部查询区：双栏 + 作物剪影 */
.cd-hero {
  position: relative; overflow: hidden;
  max-width: 1320px; margin: 16px auto 0; padding: 40px 36px;
  display: flex; align-items: center; gap: 32px;
  border-radius: 20px;
  color: #fff;
  background:
    radial-gradient(640px 260px at 88% 8%, rgba(217, 154, 43, .30), transparent 60%),
    linear-gradient(135deg, #14351f 0%, #2e7d32 58%, #43a047 100%);
  box-shadow: 0 12px 34px rgba(20, 53, 31, .28);
}
.hero-text { flex: 1; min-width: 0; position: relative; z-index: 2; }
.hero-kicker {
  display: inline-block; font-size: 12px; letter-spacing: 2px;
  color: #ffe6b0; border: 1px solid rgba(217, 154, 43, .45);
  border-radius: 20px; padding: 3px 12px; margin-bottom: 14px;
  background: rgba(217, 154, 43, .12);
}
.cd-hero h1 { margin: 0 0 10px; font-size: 30px; letter-spacing: 1px; color: #fff; }
.cd-hero p { margin: 0 0 24px; max-width: 560px; font-size: 14px; line-height: 1.8; color: rgba(255, 255, 255, .9); }
.cd-search { display: flex; gap: 12px; max-width: 560px; }
.cd-hint { margin-top: 14px; font-size: 12.5px; color: rgba(255, 255, 255, .72); }

/* 右侧预览卡 */
.hero-preview {
  position: relative; z-index: 2; flex: 0 0 280px;
  background: rgba(255, 253, 248, .14); border: 1px solid rgba(255, 255, 255, .25);
  border-radius: 16px; padding: 18px; cursor: pointer;
  backdrop-filter: blur(8px);
  transition: transform .18s ease, background .18s ease;
}
.hero-preview:hover { transform: translateY(-3px); background: rgba(255, 253, 248, .2); }
.hero-preview--empty { cursor: default; }
.preview-qr {
  width: 92px; height: 92px; border-radius: 10px; overflow: hidden;
  background: #fff; padding: 6px; margin-bottom: 12px;
}
.preview-qr img { width: 100%; height: 100%; object-fit: cover; }
.preview-qr--ph {
  display: flex; align-items: center; justify-content: center;
  font-size: 34px; background: rgba(255, 255, 255, .18);
}
.preview-info { min-width: 0; }
.preview-crop { font-size: 16px; font-weight: 700; color: #fff; }
.preview-variety { margin-left: 6px; font-size: 12px; font-weight: 500; color: #ffe6b0; }
.preview-code { margin: 4px 0 6px; font-family: Consolas, Menlo, monospace; font-size: 12.5px; color: rgba(255, 255, 255, .8); word-break: break-all; }
.preview-meta { font-size: 12.5px; color: rgba(255, 255, 255, .78); }
.preview-go { margin-top: 10px; font-size: 12.5px; color: #ffe6b0; }

/* 底部作物剪影 */
.hero-silhouette {
  position: absolute; left: 24px; bottom: 0; width: 200px; height: 120px;
  opacity: .5; pointer-events: none; z-index: 1;
}

@media (max-width: 768px) {
  .cd-hero { flex-direction: column; gap: 20px; margin: 12px 14px 0; padding: 26px 18px; max-width: none; }
  .hero-preview { flex: 0 0 auto; width: 100%; }
  .cd-hero h1 { font-size: 21px; }
  .cd-search { flex-direction: column; }
  .hero-silhouette { display: none; }
}

/* 码卡片 */
.cd-body { max-width: 1320px; margin: 20px auto 0; padding: 0 32px 40px; }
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
.cd-variety { margin-left: 6px; font-size: 12px; font-weight: 500; color: #2e7d32; background: #f3ecd9; padding: 1px 7px; border-radius: 10px; }
.cd-code { margin: 4px 0 8px; font-family: Consolas, Menlo, monospace; font-size: 13px; color: #1e88e5; letter-spacing: .3px; word-break: break-all; }
.cd-meta { display: flex; align-items: center; gap: 10px; font-size: 12.5px; color: #6b8272; margin-bottom: 5px; flex-wrap: nowrap; }
.cd-meta > span { white-space: nowrap; overflow: hidden; text-overflow: ellipsis; min-width: 0; }
.cd-meta > span:first-child { flex: 0 1 auto; }
.cd-meta > span:nth-child(2) { flex: 0 0 auto; }
.cd-actions { margin-top: 10px; display: flex; gap: 8px; }

.cd-foot { padding: 0 32px 40px; text-align: center; font-size: 12px; color: #a3b3a6; }

@media (max-width: 768px) {
  .cd-header { padding: 0 14px; }
  .cd-nav { display: none; }
  .cd-body { padding: 16px 14px 30px; }
  .cd-grid { grid-template-columns: 1fr; }
}
</style>