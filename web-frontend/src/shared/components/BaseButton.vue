<script setup lang="ts">
interface Props {
  type?: 'button' | 'submit' | 'reset'
  variant?: 'primary' | 'secondary'
  loading?: boolean
  loadingText?: string
  disabled?: boolean
  block?: boolean
}

withDefaults(defineProps<Props>(), {
  type: 'button',
  variant: 'primary',
  loading: false,
  loadingText: 'LOADING...',
  disabled: false,
  block: false,
})
</script>

<template>
  <button
    :type="type"
    class="base-btn"
    :class="[`variant-${variant}`, { 'is-block': block, 'is-loading': loading }]"
    :disabled="disabled || loading"
  >
    <slot v-if="!loading" />
    <span v-else>{{ loadingText }}</span>
  </button>
</template>

<style scoped>
.base-btn {
  font-family: var(--font-mono);
  font-size: 0.9rem;
  font-weight: 600;
  letter-spacing: 0.1em;
  padding: 0.85rem 1.75rem;
  border: 1px solid var(--text-primary);
  cursor: pointer;
  transition: background-color 0.15s ease, color 0.15s ease, opacity 0.15s ease;
}

.variant-primary {
  background-color: var(--text-primary);
  color: var(--bg-primary);
}

.variant-primary:hover:not(:disabled) {
  background-color: transparent;
  color: var(--text-primary);
}

.variant-secondary {
  background-color: transparent;
  color: var(--text-primary);
  border-color: var(--border-subtle);
}

.variant-secondary:hover:not(:disabled) {
  border-color: var(--text-primary);
}

.is-block {
  width: 100%;
}

.base-btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

.is-loading {
  cursor: wait;
}
</style>
