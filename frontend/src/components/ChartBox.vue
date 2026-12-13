<template>
  <div ref="el" :style="{ height, width: '100%' }"></div>
</template>

<script setup lang="ts">
import * as echarts from 'echarts/core'
import { BarChart, GaugeChart, LineChart, PieChart } from 'echarts/charts'
import {
  GraphicComponent,
  GridComponent,
  LegendComponent,
  TitleComponent,
  TooltipComponent
} from 'echarts/components'
import { CanvasRenderer } from 'echarts/renderers'
import type { EChartsOption } from 'echarts'
import type { EChartsType } from 'echarts/core'
import { onMounted, onBeforeUnmount, ref, watch } from 'vue'

// 按需注册：只引入大屏/仪表盘实际用到的图表与组件，避免整包 echarts（1MB+）
echarts.use([LineChart, BarChart, PieChart, GaugeChart, GridComponent, TooltipComponent,
  LegendComponent, TitleComponent, GraphicComponent, CanvasRenderer])

const props = withDefaults(defineProps<{ option: EChartsOption | null; height?: string }>(), {
  height: '300px'
})

const el = ref<HTMLDivElement | null>(null)
let chart: EChartsType | null = null

const render = (): void => {
  if (chart && props.option) chart.setOption(props.option, true)
}

const resize = (): void => {
  if (chart) chart.resize()
}

onMounted(() => {
  if (el.value) chart = echarts.init(el.value)
  render()
  window.addEventListener('resize', resize)
})

watch(() => props.option, render, { deep: true })

onBeforeUnmount(() => {
  window.removeEventListener('resize', resize)
  if (chart) chart.dispose()
})
</script>
