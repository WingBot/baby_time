import { defineConfig } from 'vite'
import { createRequire } from 'module'
import path from 'path'
const require = createRequire(import.meta.url)
const uni = require('@dcloudio/vite-plugin-uni')

// https://vitejs.dev/config/
export default defineConfig({
  plugins: [uni.default()],
  resolve: {
    alias: {
      '@': path.resolve(__dirname, './'),
      '~': path.resolve(__dirname, './')
    }
  },
  server: {
    port: 5173,
    host: true,
    open: true
  }
})
