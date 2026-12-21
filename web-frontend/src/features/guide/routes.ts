import type { RouteRecordRaw } from 'vue-router'

export const guideRoutes: RouteRecordRaw[] = [
  {
    path: '/guide',
    name: 'Guide',
    component: () => import('./views/GuideView.vue'),
  },
  {
    path: '/guide/docs',
    redirect: '/guide',
  },
]
