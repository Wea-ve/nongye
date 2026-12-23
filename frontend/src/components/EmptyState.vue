<template>
  <div class="empty-state" :class="{ 'empty-state--lg': large }">
    <div class="empty-state__badge">
      <AppIcon :name="icon" :size="large ? 28 : 22" />
    </div>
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
    <div class="empty-state__text">
      <p v-if="title" class="empty-state__title">{{ title }}</p>
      <p class="empty-state__desc">{{ description }}</p>
    </div>
  </div>
</template>

<script setup lang="ts">
import AppIcon from './AppIcon.vue'

withDefaults(defineProps<{
  description?: string
  title?: string
  icon?: string
  large?: boolean
}>(), {
  description: '暂无数据',
  title: '',
  icon: 'sprout',
  large: false
})
const basket = '#d9c9a3'
const leaf = '#43a047'
const sprout = '#d99a2b'
const line = '#e9e4d2'
</script>

<style scoped>
.empty-state {
  position: relative;
  display: flex; flex-direction: column; align-items: center; justify-content: center;
  padding: 28px 12px; gap: 12px;
}
.empty-state--lg { padding: 52px 16px 44px; gap: 14px; }
.empty-state__art { position: absolute; bottom: 4px; left: 50%; transform: translateX(-50%); width: 130px; height: 92px; opacity: .55; pointer-events: none; }
.empty-state--lg .empty-state__art { width: 170px; height: 116px; opacity: .7; }
.empty-state__badge {
  position: relative; z-index: 1; width: 56px; height: 56px; border-radius: 50%;
  display: flex; align-items: center; justify-content: center; color: #2e7d32;
  background: linear-gradient(135deg, #eaf4e6, #f3ecd9); border: 1px solid #d9e6d2;
  box-shadow: 0 6px 18px rgba(46, 125, 50, .14);
}
.empty-state--lg .empty-state__badge { width: 64px; height: 64px; }
.empty-state__text { position: relative; z-index: 1; text-align: center; }
.empty-state__title { margin: 0; font-size: 15px; font-weight: 600; color: #33493a; }
.empty-state__desc { margin: 6px 0 0; font-size: 12.5px; color: #8a9a8f; }
</style>
