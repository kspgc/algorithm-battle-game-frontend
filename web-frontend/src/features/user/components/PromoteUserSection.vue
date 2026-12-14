<script setup lang="ts">
import { ref } from 'vue'
import { ShieldAlert } from 'lucide-vue-next'
import { authApi } from '@/features/auth/api'
import BasePanel from '@/shared/components/BasePanel.vue'
import BaseForm from '@/shared/components/BaseForm.vue'
import BaseInput from '@/shared/components/BaseInput.vue'

const targetUserId = ref<string | number>('')
const isLoading = ref(false)
const errorMessage = ref('')
const successMessage = ref('')

const handleSubmit = async () => {
  if (isLoading.value) return
  errorMessage.value = ''
  successMessage.value = ''

  const rawValue = String(targetUserId.value ?? '').trim()
  const idNum = Number(rawValue)

  if (!rawValue || !Number.isInteger(idNum) || idNum <= 0) {
    errorMessage.value = '請輸入有效的正整數 User ID'
    return
  }

  isLoading.value = true
  try {
    const promoted = await authApi.promoteUser(idNum)
    successMessage.value = `已將使用者 ${promoted.user_name} (#${promoted.id}) 提升為 ${promoted.role}`
    targetUserId.value = ''
  } catch (err) {
    errorMessage.value = err instanceof Error ? err.message : '提權操作失敗'
  } finally {
    isLoading.value = false
  }
}
</script>

<template>
  <BasePanel title="ADMIN" :icon="ShieldAlert">
    <BaseForm
      submit-text="PROMOTE USER"
      loading-text="PROCESSING..."
      button-variant="secondary"
      :loading="isLoading"
      :error-message="errorMessage"
      :info-message="successMessage"
      @submit="handleSubmit"
    >
      <BaseInput
        id="target-user-id"
        v-model="targetUserId"
        type="number"
        label="TARGET USER ID"
        placeholder="輸入欲提升為 operator 的使用者 ID"
        required
        :disabled="isLoading"
      />
    </BaseForm>
  </BasePanel>
</template>
