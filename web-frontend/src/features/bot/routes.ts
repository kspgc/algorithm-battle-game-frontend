import type { RouteRecordRaw } from 'vue-router'

export const botRoutes: RouteRecordRaw[] = [
  {
    path: '/bots',
    name: 'BotList',
    component: () => import('./views/BotListView.vue'),
    meta: { requiresAuth: true },
  },
  {
    path: '/bots/new',
    name: 'BotCreate',
    component: () => import('./views/BotCreateView.vue'),
    meta: { requiresAuth: true },
  },
  {
    path: '/bots/:id/edit',
    name: 'BotEdit',
    component: () => import('./views/BotEditView.vue'),
    meta: { requiresAuth: true },
  },
]
