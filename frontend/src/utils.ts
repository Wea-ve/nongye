/** 通用格式化与字典翻译 */

type DateLike = string | number | Date | null | undefined

/** 字典项：Element Plus 标签类型 */
export type TagType = '' | 'success' | 'info' | 'warning' | 'danger' | 'primary'

export interface DictItem {
  text: string
  type?: TagType
}

export interface ColorDictItem {
  text: string
  color: string
}

export function fmtTime(t: DateLike): string {
  if (!t) return '-'
  return String(t).replace('T', ' ').slice(0, 16)
}

export function fmtDate(d: DateLike): string {
  if (!d) return '-'
  return String(d).slice(0, 10)
}

export const batchStatusMap: Record<string, DictItem> = {
  PLANTING: { text: '种植中', type: 'warning' },
  HARVESTED: { text: '已采收', type: 'primary' },
  SOLD: { text: '已售罄', type: 'info' }
}

export const traceTypeMap: Record<string, ColorDictItem> = {
  HARVEST: { text: '采收', color: '#43a047' },
  INBOUND: { text: '入库', color: '#1e88e5' },
  OUTBOUND: { text: '出库', color: '#fb8c00' },
  SALE: { text: '销售', color: '#8e24aa' }
}

export const logTypeMap: Record<string, ColorDictItem> = {
  SOWING: { text: '播种', color: '#43a047' },
  FERTILIZE: { text: '施肥', color: '#6d4c41' },
  PESTICIDE: { text: '打药', color: '#e53935' },
  IRRIGATE: { text: '灌溉', color: '#1e88e5' },
  WEED: { text: '除草', color: '#fdd835' }
}

export const complaintStatusMap: Record<string, DictItem> = {
  PENDING: { text: '待处理', type: 'danger' },
  PROCESSING: { text: '处理中', type: 'warning' },
  CLOSED: { text: '已关闭', type: 'info' }
}

export const complaintTypeMap: Record<string, string> = {
  QUALITY: '质量问题',
  WEIGHT: '缺斤少两',
  FAKE: '信息不实',
  OTHER: '其他'
}

/** 流转记录接收方展示：无具名接收方时按类型给业务化表述，出库从备注提取下游名称 */
export function receiverText(r: { type?: string; toUserName?: string | null; remark?: string | null }): string {
  if (r.toUserName) return r.toUserName
  if (r.type === 'HARVEST') return '农户自留'
  if (r.type === 'OUTBOUND') {
    const m = /发往[:：]\s*(.+)/.exec(r.remark || '')
    return m ? m[1] : '下游渠道'
  }
  return '—'
}

/** 触发浏览器下载文件流（blob 响应透传自 axios 拦截器） */
export function downloadBlob(res: { data: BlobPart }, filename: string): void {
  const url = window.URL.createObjectURL(new Blob([res.data]))
  const a = document.createElement('a')
  a.href = url
  a.download = filename
  a.click()
  window.URL.revokeObjectURL(url)
}
