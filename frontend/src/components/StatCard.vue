<template>
  <div class="stat-card">
    <div class="stat-icon" :style="{ background: color }">
      <AppIcon :name="icon" :size="22" color="#fff" />
    </div>
    <div>
      <div class="stat-value">{{ value }}</div>
      <div class="stat-label">{{ label }}</div>
    </div>
  </div>
</template>

<script setup lang="ts">
import AppIcon from './AppIcon.vue'

withDefaults(defineProps<{
  value?: number | string
  label?: string
  icon?: string
  color?: string
}>(), {
  value: 0,
  label: '',
  icon: 'sprout',
  color: 'linear-gradient(135deg, #43a047, #2e7d32)'
})
</script>

<style scoped>
.stat-icon { display: flex; align-items: center; justify-content: center; }
</style>
