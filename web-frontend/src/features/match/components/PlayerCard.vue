<script setup lang="ts">
import type { PlayerRef } from '../api'

defineProps<{
  player: PlayerRef
  label: string
}>()
</script>

<template>
  <div class="player-card">
    <span class="side-label">{{ label }}</span>
    <span class="bot-name">{{ player.bot_name }}</span>
    <span class="user-name">{{ player.user_name }}</span>
    <span class="language-badge">{{ player.language.toUpperCase() }}</span>
  </div>
</template>

<style scoped>
.player-card {
  display: flex;
  flex-direction: column;
  gap: 0.35rem;
  padding: 1.25rem;
  border: 1px solid var(--border-subtle);
  background-color: var(--bg-secondary);
  min-width: 0;
}

.side-label {
  font-family: var(--font-mono);
  font-size: 0.65rem;
  letter-spacing: 0.1em;
  color: var(--text-secondary);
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

.user-name {
  font-family: var(--font-mono);
  font-size: 0.75rem;
  color: var(--text-secondary);
}

.language-badge {
  align-self: flex-start;
  margin-top: 0.35rem;
  font-family: var(--font-mono);
  font-size: 0.65rem;
  letter-spacing: 0.08em;
  padding: 0.15rem 0.4rem;
  border: 1px solid var(--border-subtle);
  color: var(--text-primary);
}
</style>
