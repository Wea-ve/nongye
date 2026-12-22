<template>
  <div class="page">
    <div class="page-head"><div class="page-title">溯源查询</div></div>

    <el-card shadow="never">
      <div class="toolbar">
        <el-input v-model="traceCode" placeholder="输入溯源码" clearable style="width: 280px" @keyup.enter="query">
          <template #prefix><AppIcon name="search" :size="15" /></template>
        </el-input>
        <el-button type="primary" @click="query">查询</el-button>
        <el-button v-if="batch" @click="openPublic">打开消费者页面</el-button>
      </div>

      <el-descriptions v-if="batch" :column="3" border size="large">
        <el-descriptions-item label="批次号">{{ batch.batchNo }}</el-descriptions-item>
        <el-descriptions-item label="作物">{{ batch.cropName || '-' }}</el-descriptions-item>
        <el-descriptions-item label="品种">{{ batch.variety || '-' }}</el-descriptions-item>
        <el-descriptions-item label="农户">{{ batch.farmerName || '-' }}</el-descriptions-item>
        <el-descriptions-item label="产地">{{ batch.landLocation || '-' }}</el-descriptions-item>
        <el-descriptions-item label="状态">
          <el-tag :type="batchStatusMap[batch.status]?.type" size="small">{{ batchStatusMap[batch.status]?.text }}</el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="溯源码">{{ batch.traceCode || '-' }}</el-descriptions-item>
        <el-descriptions-item label="采收日期">{{ fmtDate(batch.actualHarvestDate) }}</el-descriptions-item>
        <el-descriptions-item label="采收重量">{{ batch.harvestWeight ? batch.harvestWeight + ' 斤' : '-' }}</el-descriptions-item>
      </el-descriptions>
      <el-empty v-else-if="searched" description="未找到该批次，请核对溯源码" />
      <el-empty v-else description="输入溯源码查询批次信息" />

      <!-- 哈希链校验（防篡改） -->
      <div v-if="batch && result.chain" class="chain-box">
        <div class="chain-head">
          <span>⛓ 流转记录防篡改校验</span>
          <el-button v-if="result.chain.legacy" size="small" type="primary" plain :loading="backfilling" @click="backfill">
            为 {{ result.chain.legacy }} 条历史记录补链
          </el-button>
        </div>
        <el-alert
v-if="result.chain.ok" type="success" :closable="false" show-icon
                  :title="`⛓ 链式校验通过（SHA-256）｜已上链 ${result.chain.hashed}/${result.chain.total} 条${result.chain.legacy ? `，${result.chain.legacy} 条历史记录未上链` : ''}`" />
        <el-alert
v-else type="error" :closable="false" show-icon
                  :title="`⚠ 链式校验失败｜${result.chain.brokenReason || '哈希不匹配'}（记录 ID ${result.chain.brokenAt}）`" />

        <div class="chain-nodes">
          <span v-for="n in result.chain.nodes" :key="n.id" class="chain-chip" :class="n.ok ? 'ok' : 'bad'">
            {{ n.type }} · {{ n.digest }}
          </span>
        </div>
        <div class="chain-tip">
          校验原理：每条流转记录的 record_hash = SHA-256(批次|类型|数量|时间|双方|地点|备注 + 上一条哈希)。
          直接改数据库任何一条记录，其自身哈希与后续记录的 prev_hash 都会对不上，此处立即变红。
        </div>
      </div>
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { computed, ref } from 'vue'
import { ElMessage } from 'element-plus'
import http from '../../api/http'
import AppIcon from '../../components/AppIcon.vue'
import { batchStatusMap, fmtDate } from '../../utils'
import type { AdminTraceData, CropBatch } from '../../types'

const traceCode = ref<string>('')
const batch = computed<CropBatch | undefined>(() => result.value.batch ?? undefined)
const searched = ref<boolean>(false)
const result = ref<AdminTraceData>({})

async function query(): Promise<void> {
  const code = traceCode.value.trim()
  if (!code) return
  result.value = await http.get<AdminTraceData>('/api/admin/trace', { params: { traceCode: code } })
  searched.value = true
}

const openPublic = (): Window | null => window.open(`/app/trace/${batch.value!.traceCode}`, '_blank')

const backfilling = ref<boolean>(false)
async function backfill(): Promise<void> {
  if (!batch.value) return
  backfilling.value = true
  try {
    const res = await http.post<{ fixed: number; chain: AdminTraceData['chain'] }>(
      '/api/admin/trace/chain-backfill', null, { params: { batchId: batch.value.id } })
    result.value.chain = res.chain
    ElMessage.success(`已补链 ${res.fixed} 条`)
  } finally {
    backfilling.value = false
  }
}
</script>

<style scoped>
.chain-box { margin-top: 16px; }
.chain-head { display: flex; align-items: center; justify-content: space-between; margin-bottom: 10px; font-weight: 600; color: #33493a; }
.chain-nodes { margin-top: 10px; display: flex; flex-wrap: wrap; gap: 8px; }
.chain-chip {
  font-family: Consolas, monospace; font-size: 12px; padding: 3px 8px;
  border-radius: 6px; border: 1px solid #d9e6d2; background: #f3ecd9; color: #2e9e5b;
}
.chain-chip.bad { border-color: #f0c2c2; background: #fdf3f3; color: #e04f4f; }
.chain-tip { margin-top: 10px; color: #8a9a8f; font-size: 12.5px; line-height: 1.7; }
</style>
