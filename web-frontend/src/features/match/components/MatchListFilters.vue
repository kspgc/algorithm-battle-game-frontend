<script setup lang="ts">
import type { MatchStatus } from '../api'

const status = defineModel<MatchStatus | null>('status', { required: true })
const mine = defineModel<boolean>('mine', { required: true })

const tabs: { value: MatchStatus | null; label: string }[] = [
  { value: null, label: 'ALL' },
  { value: 'queued', label: 'QUEUED' },
  { value: 'running', label: 'RUNNING' },
  { value: 'finished', label: 'FINISHED' },
  { value: 'failed', label: 'FAILED' },
]
</script>

<template>
  <div class="filters">
    <div class="status-tabs" role="tablist" aria-label="Match status filter">
      <button
        v-for="tab in tabs"
        :key="tab.label"
        type="button"
        role="tab"
        class="tab"
        :class="{ 'is-active': status === tab.value }"
        :aria-selected="status === tab.value"
        @click="status = tab.value"
      >
        {{ tab.label }}
      </button>
    </div>

    <button
      type="button"
      class="mine-toggle"
      :class="{ 'is-active': mine }"
      :aria-pressed="mine"
      @click="mine = !mine"
    >
      MINE ONLY
    </button>
  </div>
</template>

<style scoped>
.filters {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 1rem;
  flex-wrap: wrap;
}

.status-tabs {
  display: flex;
  flex-wrap: wrap;
  gap: 0.5rem;
}

.tab,
.mine-toggle {
  font-family: var(--font-mono);
  font-size: 0.75rem;
  letter-spacing: 0.08em;
  padding: 0.45rem 0.75rem;
  background: transparent;
  border: 1px solid var(--border-subtle);
  color: var(--text-secondary);
  cursor: pointer;
  transition: color 0.15s ease, border-color 0.15s ease;
}

.tab:hover,
.mine-toggle:hover {
  color: var(--text-primary);
  border-color: var(--text-secondary);
}

.tab.is-active,
.mine-toggle.is-active {
  color: var(--bg-primary);
  background-color: var(--text-primary);
  border-color: var(--text-primary);
}
</style>
