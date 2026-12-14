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
  display: inline-flex;
  align-items: center;
  justify-content: center;
  font-family: var(--font-mono);
  font-size: 0.85rem;
  font-weight: 600;
  letter-spacing: 0.1em;
  padding: 0.85rem 1.75rem;
  border: 1px solid var(--text-primary);
  border-radius: 0;
  cursor: pointer;
  user-select: none;
  transition: background-color 0.15s ease, color 0.15s ease, border-color 0.15s ease, transform 0.08s ease;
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

.base-btn:active:not(:disabled) {
  transform: translateY(1px);
}

.is-block {
  display: flex;
  width: 100%;
}

.base-btn:disabled {
  opacity: 0.35;
  cursor: not-allowed;
}

.is-loading {
  opacity: 0.75;
  cursor: wait;
}
</style>
