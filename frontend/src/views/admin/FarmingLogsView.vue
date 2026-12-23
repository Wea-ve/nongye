<template>
  <div class="page">
    <div class="page-head"><div class="page-title">农事监管（全平台）</div></div>

    <el-card shadow="never">
      <div class="toolbar">
        <el-input
v-model="keyword" placeholder="搜索批次号 / 作物 / 农户 / 类型" clearable style="width: 280px"
                  @keyup.enter="onClear" @clear="onClear">
          <template #prefix><el-icon><Search /></el-icon></template>
        </el-input>
        <el-button type="primary" @click="onSearch">查询</el-button>
      </div>

      <el-table :data="filteredLogs" v-loading="loading">
        <el-table-column prop="logDate" label="日期" width="110" />
        <el-table-column label="类型" width="90">
          <template #default="{ row }">
            <el-tag size="small" effect="plain">{{ logTypeMap[row.logType]?.text || row.logType }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="batchNo" label="批次号" min-width="170" />
        <el-table-column prop="cropName" label="作物" width="90" />
        <el-table-column prop="farmerName" label="农户" width="100" />
        <el-table-column label="物料 · 用量" min-width="170">
          <template #default="{ row }">
            <span v-if="row.material" class="mat-cell">
              {{ row.material }}<span v-if="row.dosage" class="mat-dosage">（{{ row.dosage }}）</span>
            </span>
            <span v-else class="mat-empty">—</span>
          </template>
        </el-table-column>
        <el-table-column prop="content" label="备注" min-width="180" show-overflow-tooltip />
      </el-table>
      <EmptyState v-if="!loading && !filteredLogs.length" :description="applied ? '没有匹配的农事记录，换个关键词试试' : '暂无农事记录'" icon="sprout" />
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue'
import { Search } from '@element-plus/icons-vue'
import http from '../../api/http'
import EmptyState from '../../components/EmptyState.vue'
import { logTypeMap } from '../../utils'
import type { FarmingLog } from '../../types'

const logs = ref<FarmingLog[]>([])
const keyword = ref<string>('')
const applied = ref<string>('')
const loading = ref<boolean>(false)

const filteredLogs = computed<FarmingLog[]>(() => {
  const kw = applied.value.trim().toLowerCase()
  if (!kw) return logs.value
  return logs.value.filter(l =>
    [l.batchNo, l.cropName, l.farmerName, logTypeMap[l.logType]?.text, l.material]
      .filter(Boolean)
      .some(v => String(v).toLowerCase().includes(kw))
  )
})

function onSearch(): void { applied.value = keyword.value }
function onClear(): void { keyword.value = ''; applied.value = '' }

onMounted(async () => {
  loading.value = true
  try { logs.value = await http.get<FarmingLog[]>('/api/admin/farming-logs') } finally { loading.value = false }
})
</script>

<style scoped>
.mat-dosage { margin-left: 4px; color: #6b8272; }
.mat-empty { color: #c2cbc4; }
</style>
