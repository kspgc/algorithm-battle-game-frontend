import type { RouteRecordRaw } from 'vue-router'

export const lobbyRoutes: RouteRecordRaw[] = [
  {
    path: '/lobby',
    name: 'Lobby',
    component: () => import('./views/LobbyView.vue'),
    meta: { requiresAuth: true },
  },
]
