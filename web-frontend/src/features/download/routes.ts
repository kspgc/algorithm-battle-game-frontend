import type { RouteRecordRaw } from 'vue-router'

export const downloadRoutes: RouteRecordRaw[] = [
  {
    path: '/download',
    name: 'Download',
    component: () => import('./views/DownloadView.vue'),
  },
]
