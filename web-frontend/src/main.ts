import './shared/styles/tokens.css'

import { createApp } from 'vue'
import { createPinia } from 'pinia'
import App from './App.vue'
import router from './router'
import { useAuthStore } from '@/shared/stores/auth'

const app = createApp(App)

app.use(createPinia())
app.use(router)

window.addEventListener('auth:unauthorized', () => {
  const authStore = useAuthStore()
  authStore.clearAuth()

  const currentRoute = router.currentRoute.value
  if (currentRoute.name === 'Login') return
  router.push({ name: 'Login', query: { redirect: currentRoute.fullPath } })
})

app.mount('#app')
