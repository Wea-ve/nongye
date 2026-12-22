<template>
  <el-icon :size="size" :color="color" class="app-icon">
    <component :is="resolved" />
  </el-icon>
</template>

<script setup lang="ts">
import { computed } from 'vue'
import {
  House, Notebook, PriceTag, Document, Goods, Coin, Tools,
  Download, Upload, Box, Search, DataAnalysis, Monitor, User, Message,
  Grape, Refresh, Cellphone, Bell, Ticket, CollectionTag, ShoppingCart,
  Postcard, Orange, List, Location, Lock, ShoppingTrolley, ChatDotRound,
  CircleCheck, CircleClose, Microphone, Camera, Picture, Star, Handbag,
  DataBoard, Tickets, Files, LocationInformation, Warning,
  OfficeBuilding, Delete, PictureRounded, GoldMedal, Money, Clock,
  Crop, Apple, Cherry, Van
} from '@element-plus/icons-vue'

// 语义名 → 已注册的 Element Plus 线性图标组件
const MAP: Record<string, unknown> = {
  home: House, sprout: Orange, notebook: Notebook, bookmark: PriceTag,
  doc: Document, goods: Goods, coin: Coin, tools: Tools, inbox: Download,
  outbox: Upload, box: Box, search: Search, chart: DataAnalysis, monitor: Monitor,
  user: User, users: User, farmer: Crop, dealer: Van, message: Message, grape: Grape, crop: Crop,
  refresh: Refresh,
  phone: Cellphone, bell: Bell, ticket: Ticket, tag: CollectionTag,
  cart: ShoppingCart, postcard: Postcard, orange: Apple, list: List,
  location: Location, lock: Lock, trolley: ShoppingTrolley, chat: ChatDotRound,
  check: CircleCheck, close: CircleClose, mic: Microphone, camera: Camera,
  picture: Picture, star: Star, handbag: Handbag, board: DataBoard,
  tickets: Tickets, files: Files, locInfo: LocationInformation, warning: Warning,
  office: OfficeBuilding, delete: Delete, pictureRounded: PictureRounded,
  medal: GoldMedal, money: Money, clock: Clock, cherry: Cherry
}

const props = withDefaults(defineProps<{ name: string; size?: number | string; color?: string }>(), {
  size: 16,
  color: undefined
})

const resolved = computed(() => MAP[props.name] || List)
</script>

<style scoped>
.app-icon { vertical-align: -2px; flex: none; }
</style>
