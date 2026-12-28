<script setup lang="ts">
import { BookOpen, Bot, Download, Swords, Trophy } from 'lucide-vue-next'

const navItems = [
  {
    to: '/matches',
    label: 'MATCHES',
    description: '建立對局、查看進行中與歷史對局',
    icon: Swords,
  },
  {
    to: '/challenge',
    label: 'CHALLENGE',
    description: '進入挑戰區，與公開分享的 Bot 對戰',
    icon: Trophy,
  },
  {
    to: '/bots',
    label: 'MY BOTS',
    description: '新增、編輯、刪除你的 Bot',
    icon: Bot,
  },
  {
    to: '/guide',
    label: 'GUIDE',
    description: '閱讀遊戲規則與 SDK 使用說明',
    icon: BookOpen,
  },
  {
    to: '/download',
    label: 'DOWNLOAD',
    description: '下載規則文件與三語言 SDK 檔案',
    icon: Download,
  },
]
</script>

<template>
  <nav class="nav-grid" aria-label="Lobby navigation">
    <RouterLink v-for="item in navItems" :key="item.to" :to="item.to" class="nav-card">
      <component :is="item.icon" :size="22" :stroke-width="1.75" />
      <span class="nav-label">{{ item.label }}</span>
      <span class="nav-description">{{ item.description }}</span>
    </RouterLink>
  </nav>
</template>

<style scoped>
.nav-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
  gap: 1rem;
}

.nav-card {
  display: flex;
  flex-direction: column;
  gap: 0.6rem;
  padding: 1.75rem;
  border: 1px solid var(--border-subtle);
  background-color: var(--bg-secondary);
  color: var(--text-primary);
  text-decoration: none;
  transition: border-color 0.15s ease, background-color 0.15s ease;
}

.nav-card:hover {
  border-color: var(--text-primary);
}

.nav-label {
  font-family: var(--font-mono);
  font-size: 0.95rem;
  font-weight: 600;
  letter-spacing: 0.1em;
}

.nav-description {
  font-size: 0.85rem;
  line-height: 1.5;
  color: var(--text-secondary);
}
</style>
