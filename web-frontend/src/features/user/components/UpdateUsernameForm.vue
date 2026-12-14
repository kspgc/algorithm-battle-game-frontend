<script setup lang="ts">
import { ref, computed, watch } from 'vue'
import { authApi } from '@/features/auth/api'
import { useAuthStore } from '@/shared/stores/auth'
import BaseForm from '@/shared/components/BaseForm.vue'
import BaseInput from '@/shared/components/BaseInput.vue'

const authStore = useAuthStore()

const newUsername = ref(authStore.user?.user_name || '')
const isLoading = ref(false)
const errorMessage = ref('')
const successMessage = ref('')

watch(
  () => authStore.user?.user_name,
  (val) => {
    if (val) newUsername.value = val
  }
)

const USERNAME_REGEX = /^[a-zA-Z0-9_]{3,20}$/

const isUnchanged = computed(() => {
  const trimmed = newUsername.value.trim()
  return !trimmed || trimmed === authStore.user?.user_name
})

const handleSubmit = async () => {
  if (isLoading.value || isUnchanged.value) return
  errorMessage.value = ''
  successMessage.value = ''

  const trimmed = newUsername.value.trim()
  if (!USERNAME_REGEX.test(trimmed)) {
    errorMessage.value = '帳號需為 3-20 碼英數字或底線 (_)'
    return
  }

  isLoading.value = true
  try {
    const updated = await authApi.updateUsername(trimmed)
    authStore.updateUser(updated)
    successMessage.value = '使用者名稱已更新'
  } catch (err) {
    errorMessage.value = err instanceof Error ? err.message : '更新名稱失敗，請稍後再試'
  } finally {
    isLoading.value = false
  }
}
</script>

<template>
  <BaseForm
    submit-text="UPDATE USERNAME"
    loading-text="SAVING..."
    :loading="isLoading"
    :error-message="errorMessage"
    :info-message="successMessage"
    @submit="handleSubmit"
  >
    <BaseInput
      id="new-username"
      v-model="newUsername"
      label="USERNAME"
      placeholder="3-20 chars (a-z, 0-9, _)"
      required
      :disabled="isLoading"
    />
  </BaseForm>
</template>
