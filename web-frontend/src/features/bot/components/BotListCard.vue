<script setup lang="ts">
import type { BotSummary } from '../api'
import type { SharedBot } from '@/features/challenge/api'
import { formatLanguage, isLanguageAvailable } from '../languages'
import DeleteBotButton from './DeleteBotButton.vue'
import PublishSharedButton from './PublishSharedButton.vue'

defineProps<{
  bot: BotSummary
  sharedId?: number | null
}>()

const emit = defineEmits<{
  deleted: [botId: number]
  published: [shared: SharedBot]
  unpublished: [botId: number]
  error: [message: string]
}>()
</script>

<template>
  <article class="bot-card">
    <div class="bot-info">
      <h2 class="bot-name">{{ bot.name }}</h2>
      <div class="bot-meta">
        <span
          class="language-badge"
          :class="{ 'is-unavailable': !isLanguageAvailable(bot.language) }"
        >
          {{ formatLanguage(bot.language) }}
        </span>
        <span class="updated-at">
          UPDATED {{ new Date(bot.updated_at).toLocaleString() }}
        </span>
      </div>
    </div>

    <div class="bot-actions">
      <PublishSharedButton
        :bot-id="bot.id"
        :shared-id="sharedId ?? null"
        @published="emit('published', $event)"
        @unpublished="emit('unpublished', $event)"
        @error="emit('error', $event)"
      />
      <RouterLink :to="`/bots/${bot.id}/edit`" class="edit-link">EDIT</RouterLink>
      <DeleteBotButton
        :bot-id="bot.id"
        @deleted="emit('deleted', $event)"
        @error="emit('error', $event)"
      />
    </div>
  </article>
</template>

<style scoped>
.bot-card {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 1.5rem;
  padding: 1.5rem;
  border: 1px solid var(--border-subtle);
  background-color: var(--bg-secondary);
}

.bot-info {
  display: flex;
  flex-direction: column;
  gap: 0.6rem;
  min-width: 0;
}

.bot-name {
  font-family: var(--font-mono);
  font-size: 1rem;
  font-weight: 600;
  color: var(--text-primary);
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.bot-meta {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  flex-wrap: wrap;
}

.language-badge {
  font-family: var(--font-mono);
  font-size: 0.7rem;
  letter-spacing: 0.08em;
  padding: 0.2rem 0.45rem;
  border: 1px solid var(--border-subtle);
  color: var(--text-primary);
}

.language-badge.is-unavailable {
  color: #f59e0b;
  border-color: rgba(245, 158, 11, 0.45);
}

.updated-at {
  font-family: var(--font-mono);
  font-size: 0.7rem;
  letter-spacing: 0.05em;
  color: var(--text-secondary);
}

.bot-actions {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  flex-shrink: 0;
}

.edit-link {
  font-family: var(--font-mono);
  font-size: 0.75rem;
  letter-spacing: 0.08em;
  padding: 0.4rem 0.6rem;
  border: 1px solid var(--border-subtle);
  color: var(--text-primary);
  text-decoration: none;
  transition: border-color 0.15s ease;
}

.edit-link:hover {
  border-color: var(--text-primary);
}
</style>
