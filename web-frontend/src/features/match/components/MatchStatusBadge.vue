<script setup lang="ts">
import { computed } from 'vue'
import type { MatchStatus } from '../api'

const props = defineProps<{
  status: MatchStatus
}>()

const LABELS: Record<MatchStatus, string> = {
  queued: 'QUEUED',
  running: 'RUNNING',
  finished: 'FINISHED',
  failed: 'FAILED',
}

const label = computed(() => LABELS[props.status])
</script>

<template>
  <span class="status-badge" :class="`status-${status}`">{{ label }}</span>
</template>

<style scoped>
.status-badge {
  display: inline-flex;
  align-items: center;
  font-family: var(--font-mono);
  font-size: 0.7rem;
  font-weight: 600;
  letter-spacing: 0.08em;
  padding: 0.2rem 0.5rem;
  border: 1px solid currentColor;
}

.status-queued {
  color: #f59e0b;
}

.status-running {
  color: #3b82f6;
}

.status-finished {
  color: #22c55e;
}

.status-failed {
  color: #ef4444;
}
</style>
