<template>
  <!-- 按需引入后不再 app.use(ElementPlus)，语言包由 ConfigProvider 提供 -->
  <el-config-provider :locale="zhCn">
    <router-view />
  </el-config-provider>
</template>

<script setup lang="ts">
import zhCn from 'element-plus/es/locale/lang/zh-cn'
</script>