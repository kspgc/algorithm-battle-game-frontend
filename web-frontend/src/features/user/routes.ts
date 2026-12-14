import type { RouteRecordRaw } from 'vue-router'

export const userRoutes: RouteRecordRaw[] = [
  {
    path: '/user',
    name: 'UserSettings',
    component: () => import('./views/UserView.vue'),
    meta: { requiresAuth: true },
  },
]
