import { createApp } from 'vue'
import type { Component } from 'vue'
import * as ElementPlusIcons from '@element-plus/icons-vue'
import App from './App.vue'
import router from './router'
import './style.css'
// Element Plus 组件由 unplugin-vue-components 按需引入（含样式），这里只补命令式组件的样式
import 'element-plus/theme-chalk/base.css'
import 'element-plus/theme-chalk/el-message.css'
import 'element-plus/theme-chalk/el-message-box.css'
import 'element-plus/theme-chalk/el-loading.css'

const app = createApp(App)
// 图标组件需要显式注册：按需解析器只处理 el-* 组件，<Bell />、<Fold /> 这类图标不会被自动引入
for (const [name, icon] of Object.entries(ElementPlusIcons)) {
  app.component(name, icon as Component)
}
app.use(router).mount('#app')