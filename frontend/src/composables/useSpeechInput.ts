import { onBeforeUnmount, ref, type Ref } from 'vue'

/**
 * 浏览器原生语音输入（Web Speech API）
 * 无需后端与第三方 SDK，识别结果以文本回调交给调用方填入输入框。
 */

interface SpeechAlternative {
  transcript: string
}

interface SpeechResult {
  isFinal: boolean
  [index: number]: SpeechAlternative
}

interface SpeechResultList {
  length: number
  [index: number]: SpeechResult
}

interface SpeechResultEvent {
  resultIndex: number
  results: SpeechResultList
}

interface SpeechRecognitionLike {
  lang: string
  continuous: boolean
  interimResults: boolean
  onresult: ((e: SpeechResultEvent) => void) | null
  onerror: ((e: { error: string }) => void) | null
  onend: (() => void) | null
  start: () => void
  stop: () => void
  abort: () => void
}

type SpeechRecognitionCtor = new () => SpeechRecognitionLike

/** 识别到文本时的回调：isFinal 为 false 表示临时结果，可实时预览 */
export type SpeechTextHandler = (text: string, isFinal: boolean) => void

export interface SpeechInput {
  /** 当前浏览器是否支持语音识别 */
  supported: Ref<boolean>
  /** 是否正在收音 */
  listening: Ref<boolean>
  start: () => void
  stop: () => void
  toggle: () => void
}

export function useSpeechInput(onText: SpeechTextHandler): SpeechInput {
  const scope = window as unknown as {
    SpeechRecognition?: SpeechRecognitionCtor
    webkitSpeechRecognition?: SpeechRecognitionCtor
  }
  const Ctor = scope.SpeechRecognition || scope.webkitSpeechRecognition
  const supported = ref<boolean>(!!Ctor)
  const listening = ref<boolean>(false)
  let recognition: SpeechRecognitionLike | null = null

  function ensure(): SpeechRecognitionLike | null {
    if (!Ctor) return null
    if (recognition) return recognition
    const rec = new Ctor()
    rec.lang = 'zh-CN'
    rec.continuous = false
    rec.interimResults = true
    rec.onresult = (e: SpeechResultEvent) => {
      let text = ''
      let isFinal = false
      for (let i = e.resultIndex; i < e.results.length; i += 1) {
        const item = e.results[i]
        text += item[0]?.transcript ?? ''
        if (item.isFinal) isFinal = true
      }
      if (text) onText(text, isFinal)
    }
    // 权限拒绝、无麦克风、网络异常等统一按“结束收音”处理，由调用方给提示
    rec.onerror = () => {
      listening.value = false
    }
    rec.onend = () => {
      listening.value = false
    }
    recognition = rec
    return recognition
  }

  function start(): void {
    const rec = ensure()
    if (!rec) return
    try {
      rec.start()
      listening.value = true
    } catch {
      // 已在收音状态再次 start 会抛 InvalidStateError，忽略即可
      listening.value = false
    }
  }

  function stop(): void {
    recognition?.stop()
    listening.value = false
  }

  function toggle(): void {
    if (listening.value) stop()
    else start()
  }

  onBeforeUnmount(stop)

  return { supported, listening, start, stop, toggle }
}
