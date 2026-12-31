<script setup lang="ts">
import { Download } from 'lucide-vue-next'
import PageLayout from '@/shared/layouts/PageLayout.vue'
import BasePanel from '@/shared/components/BasePanel.vue'

const baseUrl = import.meta.env.BASE_URL

const files = [
  {
    name: 'tutorial.md',
    label: 'tutorial.md',
    description: 'Bot 開發新手教學（含多語言除錯 Log 指南）',
  },
  {
    name: '角色介紹.md',
    label: '角色介紹.md',
    description: '全角色圖鑑、技能機制與動畫介紹',
  },
  {
    name: 'rule.md',
    label: 'rule.md',
    description: '遊戲規則與操作方式說明書',
  },
  {
    name: 'sdk.md',
    label: 'sdk.md',
    description: 'Bot SDK 使用說明',
  },
  {
    name: 'abg.py',
    label: 'abg.py',
    description: 'Python SDK',
  },
  {
    name: 'abg.js',
    label: 'abg.js',
    description: 'JavaScript SDK',
  },
  {
    name: 'abg.hpp',
    label: 'abg.hpp',
    description: 'C++ SDK',
  },
  {
    name: 'abg.rs',
    label: 'abg.rs',
    description: 'Rust SDK',
  },
  {
    name: 'localmatch.py',
    label: 'localmatch.py',
    description: 'Python 本機對戰執行器',
  },
  {
    name: 'localmatch.rs',
    label: 'localmatch.rs',
    description: 'Rust 本機對戰執行器',
  },
  {
    name: 'localmatch.cpp',
    label: 'localmatch.cpp',
    description: 'C++ 本機對戰執行器',
  },
  {
    name: 'localmatch.md',
    label: 'localmatch.md',
    description: 'LocalMatch 操作說明',
  },
]
</script>

<template>
  <PageLayout title="DOWNLOAD" max-width="780px">
    <BasePanel title="SDK & Documents">
      <ul class="file-list">
        <li v-for="file in files" :key="file.name" class="file-row">
          <div class="file-info">
            <span class="file-label">{{ file.label }}</span>
            <span class="file-description">{{ file.description }}</span>
          </div>
          <a
            class="download-link"
            :href="`${baseUrl}download/${file.name}`"
            :download="file.name"
          >
            <Download :size="16" :stroke-width="2" />
            <span>DOWNLOAD</span>
          </a>
        </li>
      </ul>
    </BasePanel>
  </PageLayout>
</template>

<style scoped>
.file-list {
  display: flex;
  flex-direction: column;
  list-style: none;
  padding: 0;
  margin: 0;
}

.file-row {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 1rem;
  padding: 1rem 0;
  border-bottom: 1px solid var(--border-subtle);
}

.file-row:last-child {
  border-bottom: none;
  padding-bottom: 0;
}

.file-row:first-child {
  padding-top: 0;
}

.file-info {
  display: flex;
  flex-direction: column;
  gap: 0.25rem;
}

.file-label {
  font-family: var(--font-mono);
  font-size: 0.85rem;
  font-weight: 600;
  letter-spacing: 0.08em;
  color: var(--text-primary);
}

.file-description {
  font-size: 0.85rem;
  color: var(--text-secondary);
}

.download-link {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
  padding: 0.55rem 1rem;
  border: 1px solid var(--border-subtle);
  font-family: var(--font-mono);
  font-size: 0.75rem;
  letter-spacing: 0.06em;
  color: var(--text-primary);
  text-decoration: none;
  white-space: nowrap;
  transition: border-color 0.15s ease;
}

.download-link:hover {
  border-color: var(--text-primary);
}
</style>
