import type { RouteRecordRaw } from 'vue-router'

export const matchRoutes: RouteRecordRaw[] = [
  {
    path: '/matches',
    name: 'MatchList',
    component: () => import('./views/MatchListView.vue'),
    meta: { requiresAuth: true },
  },
  {
    path: '/matches/new',
    name: 'MatchCreate',
    component: () => import('./views/MatchCreateView.vue'),
    meta: { requiresAuth: true },
  },
  {
    path: '/matches/:id',
    name: 'MatchDetail',
    component: () => import('./views/MatchDetailView.vue'),
    meta: { requiresAuth: true },
  },
  {
    path: '/matches/:id/replay',
    name: 'MatchReplay',
    component: () => import('./views/MatchReplayView.vue'),
    meta: { requiresAuth: true },
  },
]
