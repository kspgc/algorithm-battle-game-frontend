<script setup lang="ts">
import { ref, computed } from 'vue'
import { Eye, EyeOff } from 'lucide-vue-next'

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

const props = withDefaults(defineProps<Props>(), {
  type: 'text',
  placeholder: '',
  required: false,
  autofocus: false,
  disabled: false,
})

const modelValue = defineModel<string | number>({ required: true })

const isPasswordVisible = ref(false)
const isPasswordField = computed(() => props.type === 'password')

const inputType = computed(() => {
  if (!isPasswordField.value) return props.type
  return isPasswordVisible.value ? 'text' : 'password'
})
</script>

<template>
  <div class="field">
    <label :for="id">{{ label }}</label>
    <div class="input-wrapper">
      <input
        :id="id"
        v-model="modelValue"
        :type="inputType"
        :placeholder="placeholder"
        :required="required"
        :autofocus="autofocus"
        :disabled="disabled"
        :autocomplete="autocomplete"
        :class="{ 'has-toggle': isPasswordField }"
      />
      <button
        v-if="isPasswordField"
        type="button"
        class="toggle-btn"
        tabindex="-1"
        :disabled="disabled"
        :title="isPasswordVisible ? '隱藏密碼' : '顯示密碼'"
        :aria-label="isPasswordVisible ? '隱藏密碼' : '顯示密碼'"
        @click="isPasswordVisible = !isPasswordVisible"
      >
        <EyeOff v-if="isPasswordVisible" :size="18" :stroke-width="1.75" />
        <Eye v-else :size="18" :stroke-width="1.75" />
      </button>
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

.input-wrapper {
  position: relative;
  display: flex;
  align-items: center;
}

.input-wrapper input {
  width: 100%;
  padding: 0.75rem 0.85rem;
  background-color: var(--bg-primary);
  border: 1px solid var(--border-subtle);
  border-radius: 0;
  color: var(--text-primary);
  font-family: var(--font-mono);
  font-size: 0.9rem;
  outline: none;
  transition: border-color 0.15s ease;
}

.input-wrapper input::placeholder {
  color: var(--text-secondary);
  opacity: 0.55;
}

.input-wrapper input.has-toggle {
  padding-right: 2.75rem;
}

.input-wrapper input:hover:not(:disabled):not(:focus) {
  border-color: var(--text-secondary);
}

.input-wrapper input:focus {
  border-color: var(--text-primary);
}

.input-wrapper input:disabled {
  opacity: 0.4;
  cursor: not-allowed;
}

.toggle-btn {
  position: absolute;
  right: 0.5rem;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  padding: 0.35rem;
  background: transparent;
  border: none;
  color: var(--text-secondary);
  cursor: pointer;
  transition: color 0.15s ease;
}

.toggle-btn:hover:not(:disabled) {
  color: var(--text-primary);
}

.toggle-btn:disabled {
  opacity: 0.4;
  cursor: not-allowed;
}
</style>
