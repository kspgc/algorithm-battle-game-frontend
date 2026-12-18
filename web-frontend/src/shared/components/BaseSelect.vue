<script setup lang="ts">
import { ChevronDown } from 'lucide-vue-next'

interface SelectOption {
  value: string
  label: string
  disabled?: boolean
  note?: string
}

interface Props {
  id: string
  label: string
  options: SelectOption[]
  required?: boolean
  disabled?: boolean
}

const props = withDefaults(defineProps<Props>(), {
  required: false,
  disabled: false,
})

const modelValue = defineModel<string>({ required: true })

const handleChange = (event: Event) => {
  modelValue.value = (event.target as HTMLSelectElement).value
}
</script>

<template>
  <div class="field">
    <label :for="id">{{ label }}</label>
    <div class="select-wrapper">
      <select
        :id="id"
        :value="modelValue"
        :required="required"
        :disabled="disabled"
        @change="handleChange"
      >
        <option
          v-for="option in props.options"
          :key="option.value"
          :value="option.value"
          :disabled="option.disabled"
          :class="{ 'is-unavailable': option.disabled }"
        >
          {{ option.label }}{{ option.note ? ` (${option.note})` : '' }}
        </option>
      </select>
      <ChevronDown
        class="select-icon"
        :size="16"
        :stroke-width="1.75"
        aria-hidden="true"
      />
    </div>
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

.select-wrapper {
  position: relative;
  display: flex;
  align-items: center;
}

.select-wrapper select {
  width: 100%;
  appearance: none;
  padding: 0.75rem 2.5rem 0.75rem 0.85rem;
  background-color: var(--bg-primary);
  border: 1px solid var(--border-subtle);
  border-radius: 0;
  color: var(--text-primary);
  font-family: var(--font-mono);
  font-size: 0.9rem;
  outline: none;
  cursor: pointer;
  transition: border-color 0.15s ease;
}

.select-wrapper select:hover:not(:disabled):not(:focus) {
  border-color: var(--text-secondary);
}

.select-wrapper select:focus {
  border-color: var(--text-primary);
}

.select-wrapper select:disabled {
  opacity: 0.4;
  cursor: not-allowed;
}

.select-wrapper option {
  background-color: var(--bg-secondary);
  color: var(--text-primary);
}

.select-wrapper option.is-unavailable {
  color: var(--text-secondary);
}

.select-icon {
  position: absolute;
  right: 0.85rem;
  color: var(--text-secondary);
  pointer-events: none;
}
</style>
