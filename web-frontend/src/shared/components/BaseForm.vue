<script setup lang="ts">
import BaseButton from './BaseButton.vue'
import StatusBanner from './StatusBanner.vue'

interface Props {
  submitText: string
  loadingText?: string
  loading?: boolean
  errorMessage?: string
  infoMessage?: string
  buttonVariant?: 'primary' | 'secondary'
  buttonBlock?: boolean
}

withDefaults(defineProps<Props>(), {
  loadingText: 'SUBMITTING...',
  loading: false,
  errorMessage: '',
  infoMessage: '',
  buttonVariant: 'primary',
  buttonBlock: false,
})

const emit = defineEmits<{
  submit: []
}>()
</script>

<template>
  <form class="base-form" novalidate @submit.prevent="emit('submit')">
    <StatusBanner type="error" :message="errorMessage" />
    <StatusBanner type="info" :message="infoMessage" />

    <slot />

    <div class="form-actions" :class="{ 'is-block': buttonBlock }">
      <BaseButton
        type="submit"
        :variant="buttonVariant"
        :block="buttonBlock"
        :loading="loading"
        :loading-text="loadingText"
      >
        <slot name="button-content">{{ submitText }}</slot>
      </BaseButton>
    </div>
  </form>
</template>

<style scoped>
.base-form {
  display: flex;
  flex-direction: column;
  gap: 1.35rem;
}

.form-actions {
  display: flex;
  justify-content: flex-end;
  margin-top: 0.4rem;
}

.form-actions.is-block {
  justify-content: stretch;
}
</style>
