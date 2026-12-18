<script setup lang="ts">
interface Props {
  id: string
  label: string
  placeholder?: string
  rows?: number
  required?: boolean
  disabled?: boolean
}

withDefaults(defineProps<Props>(), {
  placeholder: '',
  rows: 12,
  required: false,
  disabled: false,
})

const modelValue = defineModel<string>({ required: true })
</script>

<template>
  <div class="field">
    <div class="label-row">
      <label :for="id">{{ label }}</label>
      <slot name="meta" />
    </div>
    <textarea
      :id="id"
      v-model="modelValue"
      :placeholder="placeholder"
      :rows="rows"
      :required="required"
      :disabled="disabled"
      spellcheck="false"
    />
  </div>
</template>

<style scoped>
.field {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.label-row {
  display: flex;
  justify-content: space-between;
  align-items: baseline;
  gap: 1rem;
}

.field label {
  font-family: var(--font-mono);
  font-size: 0.75rem;
  letter-spacing: 0.1em;
  color: var(--text-secondary);
}

textarea {
  width: 100%;
  padding: 0.85rem;
  background-color: var(--bg-primary);
  border: 1px solid var(--border-subtle);
  border-radius: 0;
  color: var(--text-primary);
  font-family: var(--font-mono);
  font-size: 0.85rem;
  line-height: 1.55;
  resize: vertical;
  outline: none;
  transition: border-color 0.15s ease;
}

textarea::placeholder {
  color: var(--text-secondary);
  opacity: 0.55;
}

textarea:hover:not(:disabled):not(:focus) {
  border-color: var(--text-secondary);
}

textarea:focus {
  border-color: var(--text-primary);
}

textarea:disabled {
  opacity: 0.4;
  cursor: not-allowed;
}
</style>
