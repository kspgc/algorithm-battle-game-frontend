<script setup lang="ts">
interface Props {
  id: string
  label: string
  type?: string
  placeholder?: string
  required?: boolean
  autofocus?: boolean
  disabled?: boolean
  autocomplete?: string
}

withDefaults(defineProps<Props>(), {
  type: 'text',
  placeholder: '',
  required: false,
  autofocus: false,
  disabled: false,
})

const modelValue = defineModel<string>({ required: true })
</script>

<template>
  <div class="field">
    <label :for="id">{{ label }}</label>
    <input
      :id="id"
      v-model="modelValue"
      :type="type"
      :placeholder="placeholder"
      :required="required"
      :autofocus="autofocus"
      :disabled="disabled"
      :autocomplete="autocomplete"
    />
  </div>
</template>

<style scoped>
.field {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.field label {
  font-family: var(--font-mono);
  font-size: 0.75rem;
  letter-spacing: 0.1em;
  color: var(--text-secondary);
}

.field input {
  padding: 0.75rem 0.85rem;
  background-color: var(--bg-primary);
  border: 1px solid var(--border-subtle);
  color: var(--text-primary);
  font-family: var(--font-mono);
  font-size: 0.95rem;
  outline: none;
  transition: border-color 0.15s ease;
}

.field input:focus {
  border-color: var(--text-primary);
}

.field input:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}
</style>
