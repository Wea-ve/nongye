<template>
  <button
    type="button"
    class="mascot"
    :class="[`mascot--${state}`, { 'is-tapped': tapped }]"
    :title="tip"
    @click="onTap"
  >
    <svg viewBox="0 0 96 96" width="100%" height="100%" aria-hidden="true">
      <!-- 叶子小帽 -->
      <path class="mascot-hat" d="M28 30 C34 16 52 12 64 22 C54 22 44 26 38 34 Z" fill="#9ccc9f" />
      <path class="mascot-hat-vein" d="M32 28 C42 22 52 20 60 22" stroke="#5b9a63" stroke-width="1.4" fill="none" stroke-linecap="round" />
      <!-- 圆脸 -->
      <circle class="mascot-face" cx="48" cy="54" r="26" fill="#f3f9f2" stroke="#bcd8bf" stroke-width="1.6" />
      <!-- 腮红 -->
      <ellipse class="mascot-cheek" cx="34" cy="61" rx="4" ry="2.6" fill="#f6c9a8" opacity=".8" />
      <ellipse class="mascot-cheek" cx="62" cy="61" rx="4" ry="2.6" fill="#f6c9a8" opacity=".8" />
      <!-- 眼睛 -->
      <g class="mascot-eyes">
        <circle class="mascot-eye" cx="40" cy="52" r="2.6" fill="#2c4a31" />
        <circle class="mascot-eye" cx="56" cy="52" r="2.6" fill="#2c4a31" />
        <circle class="mascot-spark" cx="41" cy="51" r=".8" fill="#fff" />
        <circle class="mascot-spark" cx="57" cy="51" r=".8" fill="#fff" />
      </g>
      <!-- 嘴巴：随状态切换由 CSS 控制 -->
      <path class="mascot-mouth" d="M43 61 Q48 65 53 61" stroke="#2c4a31" stroke-width="1.6" fill="none" stroke-linecap="round" />
      <!-- 小手 -->
      <ellipse class="mascot-hand mascot-hand--l" cx="23" cy="58" rx="5" ry="4" fill="#f3f9f2" stroke="#bcd8bf" stroke-width="1.4" />
      <ellipse class="mascot-hand mascot-hand--r" cx="73" cy="58" rx="5" ry="4" fill="#f3f9f2" stroke="#bcd8bf" stroke-width="1.4" />
      <!-- 状态气泡：思考问号 -->
      <g class="mascot-bubble">
        <circle cx="74" cy="22" r="9" fill="#fff" stroke="#dcecdc" stroke-width="1.4" />
        <text x="74" y="26" text-anchor="middle" font-size="12" font-weight="700" fill="#2e7d32">?</text>
      </g>
    </svg>
    <span v-if="speech" class="mascot-speech">{{ speech }}</span>
  </button>
</template>

<script setup lang="ts">
import { computed, ref } from 'vue'

/**
 * 助手形象状态：
 * idle 空闲 / thinking 思考 / working 调用工具 / streaming 流式输出 / error 出错
 */
type MascotState = 'idle' | 'thinking' | 'working' | 'streaming' | 'error'

const props = defineProps<{ state?: MascotState }>()

const LINES = [
  '这茬菜我帮你盯着呢',
  '扫码就能看完整溯源记录',
  '有疑问随时问我，我按登记数据回答',
  '想查批次、检测报告或存放方法都可以',
  '产地、农事、流转环节都能溯源核对'
]

const tapped = ref(false)
const speech = ref('')
let speechTimer: ReturnType<typeof setTimeout> | undefined

const state = computed(() => props.state || 'idle')
const tip = computed(() => {
  switch (state.value) {
    case 'thinking': return '正在理解你的问题…'
    case 'working': return '正在核对登记数据…'
    case 'streaming': return '正在整理回答…'
    case 'error': return '回答暂时没跟上，稍后再试'
    default: return '点我打个招呼'
  }
})

function onTap(): void {
  tapped.value = true
  speech.value = LINES[Math.floor(Math.random() * LINES.length)]
  if (speechTimer) clearTimeout(speechTimer)
  speechTimer = setTimeout(() => {
    speech.value = ''
    tapped.value = false
  }, 2600)
}
</script>

<style scoped>
.mascot {
  position: relative;
  width: 64px;
  height: 64px;
  border: none;
  background: transparent;
  padding: 0;
  cursor: pointer;
  flex-shrink: 0;
  border-radius: 50%;
}
.mascot:focus-visible { outline: 2px solid #2e7d32; outline-offset: 2px; }

.mascot-face { transform-origin: 48px 54px; }
.mascot-eyes { transform-origin: 48px 52px; }

/* 空闲：呼吸浮动 + 眨眼 */
.mascot--idle { animation: mascot-float 3.2s ease-in-out infinite; }
.mascot--idle .mascot-eye { animation: mascot-blink 4s ease-in-out infinite; }

/* 思考：左右探头，显示问号气泡 */
.mascot--thinking { animation: mascot-peek 1.2s ease-in-out infinite; }
.mascot--thinking .mascot-bubble { opacity: 1; }

/* 调用工具：小手轻摆，眼睛跟随 */
.mascot--working .mascot-hand--l { animation: mascot-wave 1s ease-in-out infinite; }
.mascot--working .mascot-hand--r { animation: mascot-wave 1s ease-in-out infinite reverse; }

/* 流式：点头 */
.mascot--streaming { animation: mascot-nod 1.6s ease-in-out infinite; }
.mascot--streaming .mascot-mouth { d: path("M43 60 Q48 65 53 60"); }

/* 出错：垂嘴、轻微抖动 */
.mascot--error .mascot-mouth { d: path("M43 63 Q48 59 53 63"); }
.mascot--error { animation: mascot-shake 1.4s ease-in-out infinite; }

.mascot-bubble { opacity: 0; transition: opacity .2s; }

.mascot-speech {
  position: absolute;
  left: 72px;
  top: 6px;
  white-space: nowrap;
  background: #fff;
  border: 1px solid #dcecdc;
  color: #2c4a31;
  font-size: 12px;
  padding: 5px 10px;
  border-radius: 10px;
  box-shadow: 0 4px 12px rgba(46, 125, 50, .12);
  pointer-events: none;
  animation: mascot-pop .2s ease-out;
}
.mascot-speech::before {
  content: '';
  position: absolute;
  left: -5px;
  top: 10px;
  border: 5px solid transparent;
  border-right-color: #fff;
}

@keyframes mascot-float {
  0%, 100% { transform: translateY(0); }
  50% { transform: translateY(-4px); }
}
@keyframes mascot-blink {
  0%, 92%, 100% { transform: scaleY(1); }
  95% { transform: scaleY(.12); }
}
@keyframes mascot-peek {
  0%, 100% { transform: translateX(0) rotate(0); }
  25% { transform: translateX(-3px) rotate(-4deg); }
  75% { transform: translateX(3px) rotate(4deg); }
}
@keyframes mascot-wave {
  0%, 100% { transform: rotate(0); }
  50% { transform: rotate(-12deg); }
}
@keyframes mascot-nod {
  0%, 100% { transform: translateY(0); }
  50% { transform: translateY(3px); }
}
@keyframes mascot-shake {
  0%, 100% { transform: translateX(0); }
  25% { transform: translateX(-2px); }
  75% { transform: translateX(2px); }
}
@keyframes mascot-pop {
  from { opacity: 0; transform: translateY(4px); }
  to { opacity: 1; transform: translateY(0); }
}

@media (max-width: 640px) {
  .mascot { width: 52px; height: 52px; }
  .mascot-speech { font-size: 11px; left: 60px; }
}
</style>
