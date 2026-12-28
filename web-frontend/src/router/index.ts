import { createRouter, createWebHistory } from 'vue-router'
import { homeRoutes } from '@/features/home/routes'
import { authRoutes } from '@/features/auth/routes'
import { userRoutes } from '@/features/user/routes'
import { lobbyRoutes } from '@/features/lobby/routes'
import { botRoutes } from '@/features/bot/routes'
import { matchRoutes } from '@/features/match/routes'
import { challengeRoutes } from '@/features/challenge/routes'
import { guideRoutes } from '@/features/guide/routes'
import { downloadRoutes } from '@/features/download/routes'
import { useAuthStore } from '@/shared/stores/auth'

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes: [
    ...homeRoutes,
    ...authRoutes,
    ...userRoutes,
    ...lobbyRoutes,
    ...botRoutes,
    ...matchRoutes,
    ...challengeRoutes,
    ...guideRoutes,
    ...downloadRoutes,
  ],
})

router.beforeEach((to) => {
  const authStore = useAuthStore()

  if (to.meta.requiresAuth && !authStore.isAuthenticated) {
    return { name: 'Login', query: { redirect: to.fullPath } }
  }

  if (to.meta.guestOnly && authStore.isAuthenticated) {
    return { path: '/lobby' }
  }
})

export default router
