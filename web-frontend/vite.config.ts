import { fileURLToPath, URL } from 'node:url'
import { defineConfig } from 'vite'
import type { Plugin } from 'vite'
import vue from '@vitejs/plugin-vue'
import { demoMatch, demoReplay } from './mock/demoMatch'

function mockMatchApiPlugin(): Plugin {
  return {
    name: 'mock-match-api',
    configureServer(server) {
      server.middlewares.use('/api/v1/matches', (req, res, next) => {
        const path = (req.url ?? '').split('?')[0]
        const isMatch = path === '/mock-demo'
        const isReplay = path === '/mock-demo/replay'
        if (req.method !== 'GET' || (!isMatch && !isReplay)) {
          next()
          return
        }
        res.setHeader('Content-Type', 'application/json')
        res.end(JSON.stringify(isReplay ? demoReplay : demoMatch))
      })
    },
  }
}

export default defineConfig({
  plugins: [vue(), mockMatchApiPlugin()],
  resolve: {
    alias: {
      '@': fileURLToPath(new URL('./src', import.meta.url)),
    },
  },
  server: {
    host: '0.0.0.0',
    port: 5173,
    headers: {
      'Cross-Origin-Opener-Policy': 'same-origin',
      'Cross-Origin-Embedder-Policy': 'require-corp',
    },
    proxy: {
      '/api': {
        target: 'http://battle-platform-service:8000',
        changeOrigin: true,
      },
    },
  },
})
