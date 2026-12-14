<script setup lang="ts">
import { ref } from 'vue'
import { KeyRound } from 'lucide-vue-next'
import { authApi } from '@/features/auth/api'
import BasePanel from '@/shared/components/BasePanel.vue'
import BaseForm from '@/shared/components/BaseForm.vue'
import BaseInput from '@/shared/components/BaseInput.vue'

const oldPassword = ref('')
const newPassword = ref('')
const confirmPassword = ref('')
const isLoading = ref(false)
const errorMessage = ref('')
const successMessage = ref('')

const handleSubmit = async () => {
  if (isLoading.value) return
  errorMessage.value = ''
  successMessage.value = ''

  if (newPassword.value.length < 8 || newPassword.value.length > 128) {
    errorMessage.value = '新密碼長度需為 8-128 碼'
    return
  }
  if (oldPassword.value === newPassword.value) {
    errorMessage.value = '新密碼不能與舊密碼相同'
    return
  }
  if (newPassword.value !== confirmPassword.value) {
    errorMessage.value = '兩次輸入的新密碼不一致'
    return
  }

  isLoading.value = true
  try {
    await authApi.updatePassword(oldPassword.value, newPassword.value)
    successMessage.value = '密碼已成功更新'
    oldPassword.value = ''
    newPassword.value = ''
    confirmPassword.value = ''
  } catch (err) {
    errorMessage.value = err instanceof Error ? err.message : '修改密碼失敗'
  } finally {
    isLoading.value = false
  }
}
</script>

<template>
  <BasePanel title="SECURITY // 修改密碼" :icon="KeyRound">
    <BaseForm
      submit-text="CHANGE PASSWORD"
      loading-text="UPDATING..."
      :loading="isLoading"
      :error-message="errorMessage"
      :info-message="successMessage"
      @submit="handleSubmit"
    >
      <BaseInput
        id="old-password"
        v-model="oldPassword"
        type="password"
        label="OLD PASSWORD"
        placeholder="輸入目前密碼"
        autocomplete="current-password"
        required
        :disabled="isLoading"
      />
      <BaseInput
        id="new-password"
        v-model="newPassword"
        type="password"
        label="NEW PASSWORD"
        placeholder="8-128 碼新密碼"
        autocomplete="new-password"
        required
        :disabled="isLoading"
      />
      <BaseInput
        id="confirm-new-password"
        v-model="confirmPassword"
        type="password"
        label="CONFIRM NEW PASSWORD"
        placeholder="再次輸入新密碼"
        autocomplete="new-password"
        required
        :disabled="isLoading"
      />
    </BaseForm>
  </BasePanel>
</template>
