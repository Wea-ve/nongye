<template>
  <div class="empty-state">
    <svg class="empty-state__art" viewBox="0 0 120 90" aria-hidden="true">
      <!-- 菜篮 -->
      <path d="M28 52 h64 l-8 26 H36 z" :fill="basket" stroke="none" />
      <path d="M40 52 a20 16 0 0 1 40 0" fill="none" :stroke="basket" stroke-width="4" stroke-linecap="round" />
      <!-- 菜叶 -->
      <g :fill="leaf">
        <path d="M44 50 q-6 -14 4 -22 q2 12 -4 22z" />
        <path d="M60 48 q-2 -16 10 -22 q0 14 -10 22z" />
        <path d="M76 50 q6 -14 -4 -22 q-2 12 4 22z" />
      </g>
      <!-- 点缀小芽 -->
      <g :fill="sprout">
        <circle cx="34" cy="62" r="3" />
        <circle cx="86" cy="62" r="3" />
      </g>
      <!-- 地面线 -->
      <path d="M22 82 h76" stroke-width="2" stroke-linecap="round" :stroke="line" />
    </svg>
    <div class="empty-state__desc">{{ description }}</div>
  </div>
</template>

<script setup lang="ts">
withDefaults(defineProps<{ description?: string }>(), {
  description: '暂无数据'
})
const basket = '#d9c9a3'
const leaf = '#43a047'
const sprout = '#d99a2b'
const line = '#e9e4d2'
</script>

<style scoped>
.empty-state {
  display: flex; flex-direction: column; align-items: center; justify-content: center;
  padding: 28px 12px; gap: 14px;
}
.empty-state__art { width: 110px; height: 82px; }
.empty-state__desc { font-size: 13px; color: #8a9a8f; }
</style>
