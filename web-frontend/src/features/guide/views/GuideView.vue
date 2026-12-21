<script setup lang="ts">
import { ExternalLink, FileText, BookOpen } from 'lucide-vue-next'
import PageLayout from '@/shared/layouts/PageLayout.vue'
import BasePanel from '@/shared/components/BasePanel.vue'

const GITHUB_BASE = 'https://github.com/kspgc/algorithm-battle-game/blob/main/docs/public'

const docs = [
  {
    title: 'RULE.MD',
    description: '遊戲規則、地圖與座標、角色技能、Bot 通訊格式與 Replay JSON 格式。',
    url: `${GITHUB_BASE}/rule.md`,
    icon: BookOpen,
  },
  {
    title: 'SDK.MD',
    description: '三語言 SDK 使用說明：快速開始、通訊生命週期、API 對照與常見問題。',
    url: `${GITHUB_BASE}/sdk.md`,
    icon: FileText,
  },
]
</script>

<template>
  <PageLayout title="GUIDE" max-width="780px">
    <div class="doc-list">
      <BasePanel v-for="doc in docs" :key="doc.title" :title="doc.title" :icon="doc.icon">
        <p class="doc-description">{{ doc.description }}</p>
        <a :href="doc.url" class="doc-link" target="_blank" rel="noopener noreferrer">
          <span>在 GitHub 上閱讀</span>
          <ExternalLink :size="16" :stroke-width="2" />
        </a>
      </BasePanel>
    </div>
  </PageLayout>
</template>

<style scoped>
.doc-list {
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.doc-description {
  font-size: 0.9rem;
  line-height: 1.6;
  color: var(--text-secondary);
  margin-bottom: 1.5rem;
}

.doc-link {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
  padding: 0.65rem 1.1rem;
  border: 1px solid var(--border-subtle);
  font-family: var(--font-mono);
  font-size: 0.8rem;
  letter-spacing: 0.06em;
  color: var(--text-primary);
  text-decoration: none;
  transition: border-color 0.15s ease;
}

.doc-link:hover {
  border-color: var(--text-primary);
}
</style>
