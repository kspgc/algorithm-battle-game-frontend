<script setup lang="ts">
interface Props {
  message: string
  type?: 'error' | 'info'
}

withDefaults(defineProps<Props>(), {
  type: 'error',
})
</script>

<template>
  <div
    v-if="message"
    class="status-banner"
    :class="`type-${type}`"
    :role="type === 'error' ? 'alert' : 'status'"
  >
    {{ message }}
  </div>
</template>

<style scoped>
.status-banner {
  padding: 0.65rem 0.9rem;
  font-size: 0.85rem;
  line-height: 1.45;
  border-left: 3px solid transparent;
}

.type-error {
  border-left-color: #ef4444;
  background-color: rgba(239, 68, 68, 0.1);
  color: #fca5a5;
}

.type-info {
  border-left-color: var(--text-primary);
  background-color: rgba(250, 250, 250, 0.08);
  color: var(--text-primary);
}
</style>
