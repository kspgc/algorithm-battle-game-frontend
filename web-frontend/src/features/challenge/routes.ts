import type { RouteRecordRaw } from 'vue-router'

export const challengeRoutes: RouteRecordRaw[] = [
  {
    path: '/challenge',
    name: 'ChallengeList',
    component: () => import('./views/ChallengeListView.vue'),
    meta: { requiresAuth: true },
  },
]
