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
  padding: 0.75rem 1rem;
  font-size: 0.875rem;
  line-height: 1.4;
}

.type-error {
  border: 1px solid #ef4444;
  background-color: rgba(239, 68, 68, 0.1);
  color: #fca5a5;
}

.type-info {
  border: 1px solid var(--text-primary);
  background-color: rgba(250, 250, 250, 0.08);
  color: var(--text-primary);
}
</style>
