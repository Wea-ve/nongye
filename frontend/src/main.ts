import { createApp } from 'vue'
import App from './App.vue'
import router from './router'
import './style.css'
// Element Plus 组件由 unplugin-vue-components 按需引入（含样式），这里只补命令式组件的样式
import 'element-plus/theme-chalk/base.css'
import 'element-plus/theme-chalk/el-message.css'
import 'element-plus/theme-chalk/el-message-box.css'
import 'element-plus/theme-chalk/el-loading.css'

createApp(App).use(router).mount('#app')