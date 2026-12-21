<script setup lang="ts">
import { computed, ref } from 'vue'
import type { BotCreateRequest, Language } from '../api'
import { LANGUAGE_OPTIONS } from '../languages'
import BaseForm from '@/shared/components/BaseForm.vue'
import BaseInput from '@/shared/components/BaseInput.vue'
import BaseSelect from '@/shared/components/BaseSelect.vue'
import BaseTextarea from '@/shared/components/BaseTextarea.vue'

interface Props {
  initialName?: string
  initialLanguage?: Language
  initialSourceCode?: string
  submitText?: string
  loadingText?: string
  loading?: boolean
  errorMessage?: string
  infoMessage?: string
}

const props = withDefaults(defineProps<Props>(), {
  initialName: '',
  initialLanguage: 'python',
  initialSourceCode: '',
  submitText: 'SAVE BOT',
  loadingText: 'SAVING...',
  loading: false,
  errorMessage: '',
  infoMessage: '',
})

const emit = defineEmits<{
  submit: [payload: BotCreateRequest]
}>()

const MAX_NAME_LENGTH = 50
const MAX_CODE_BYTES = 1024 * 1024

const name = ref(props.initialName)
const language = ref<Language>(props.initialLanguage)
const sourceCode = ref(props.initialSourceCode)
const validationError = ref('')

const codeBytes = computed(() => new TextEncoder().encode(sourceCode.value).length)
const isCodeTooLarge = computed(() => codeBytes.value > MAX_CODE_BYTES)

const selectOptions = LANGUAGE_OPTIONS.map((option) => ({
  value: option.value,
  label: option.label,
  note: option.note,
}))

const handleSubmit = () => {
  if (props.loading) return
  validationError.value = ''

  const trimmedName = name.value.trim()
  if (trimmedName.length < 1 || trimmedName.length > MAX_NAME_LENGTH) {
    validationError.value = `名稱長度需介於 1–${MAX_NAME_LENGTH} 字元`
    return
  }
  if (!LANGUAGE_OPTIONS.some((option) => option.value === language.value)) {
    validationError.value = '請選擇語言'
    return
  }
  if (!sourceCode.value.trim()) {
    validationError.value = '程式碼不可為空'
    return
  }
  if (isCodeTooLarge.value) {
    validationError.value = `程式碼超過 ${MAX_CODE_BYTES} bytes 上限`
    return
  }

  emit('submit', {
    name: trimmedName,
    language: language.value,
    source_code: sourceCode.value,
  })
}
</script>

<template>
  <BaseForm
    :submit-text="submitText"
    :loading-text="loadingText"
    :loading="loading"
    :error-message="validationError || errorMessage"
    :info-message="infoMessage"
    @submit="handleSubmit"
  >
    <BaseInput
      id="bot-name"
      v-model="name"
      label="NAME"
      placeholder="1–50 chars"
      :disabled="loading"
    />

    <BaseSelect
      id="bot-language"
      v-model="language"
      label="LANGUAGE"
      :options="selectOptions"
      :disabled="loading"
    />

    <BaseTextarea
      id="bot-source-code"
      v-model="sourceCode"
      label="SOURCE CODE"
      placeholder="paste your bot src here..."
      :rows="16"
      :disabled="loading"
    >
      <template #meta>
        <span class="byte-counter" :class="{ 'is-over': isCodeTooLarge }">
          {{ codeBytes }} / {{ MAX_CODE_BYTES }} bytes
        </span>
      </template>
    </BaseTextarea>
  </BaseForm>
</template>

<style scoped>
.byte-counter {
  font-family: var(--font-mono);
  font-size: 0.7rem;
  letter-spacing: 0.05em;
  color: var(--text-secondary);
}

.byte-counter.is-over {
  color: #ef4444;
}
</style>
