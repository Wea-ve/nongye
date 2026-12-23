import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import Components from 'unplugin-vue-components/vite'
import { ElementPlusResolver } from 'unplugin-vue-components/resolvers'

// SPA 部署在 Spring Boot 的 /app/ 路径下
export default defineConfig({
  base: '/app/',
  plugins: [
    vue(),
    // Element Plus 组件 + 样式按需引入（模板里用到哪个才打包哪个）
    Components({ resolvers: [ElementPlusResolver({ importStyle: 'css' })], dts: false })
  ],
  build: {
    outDir: '../src/main/resources/static/app',
    emptyOutDir: true,
    chunkSizeWarningLimit: 700,
    rollupOptions: {
      output: {
        // 第三方依赖单独分包，利用浏览器长缓存
        manualChunks(id) {
          if (!id.includes('node_modules')) return
          // 图标库单独分包：与 Element Plus 组件本体分离，便于长缓存与按需加载
          if (id.includes('@element-plus/icons-vue')) return 'vendor-icons'
          if (id.includes('element-plus')) return 'vendor-element'
          if (id.includes('echarts') || id.includes('zrender')) return 'vendor-echarts'
          if (id.includes('vue-router') || id.includes('axios') || id.includes('@vue') || id.includes('/vue/')) {
            return 'vendor-vue'
          }
        }
      }
    }
  },
  server: {
    port: 5173,
    proxy: {
      '/api': 'http://localhost:8080',
      '/qrcode': 'http://localhost:8080',
      '/uploads': 'http://localhost:8080',
      '/admin/batches/export': 'http://localhost:8080',
      '/admin/complaints/export': 'http://localhost:8080',
      '/img': 'http://localhost:8080'
    }
  }
})