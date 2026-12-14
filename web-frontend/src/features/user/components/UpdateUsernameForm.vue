<script setup lang="ts">
import { ref, watch } from 'vue'
import { Check } from 'lucide-vue-next'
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

const handleSubmit = async () => {
  if (isLoading.value) return
  errorMessage.value = ''
  successMessage.value = ''

  const trimmed = newUsername.value.trim()
  if (!USERNAME_REGEX.test(trimmed)) {
    errorMessage.value = '名稱長度需為 3–20 碼，僅允許英數字與底線 (_)'
    return
  }
  if (trimmed === authStore.user?.user_name) {
    errorMessage.value = '新名稱與目前名稱相同'
    return
  }

  isLoading.value = true
  try {
    const updated = await authApi.updateUsername(trimmed)
    authStore.updateUser(updated)
    successMessage.value = '使用者名稱已更新'
  } catch (err) {
    errorMessage.value = err instanceof Error ? err.message : '更新名稱失敗'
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
      placeholder="3-20 碼英數字或底線"
      required
      :disabled="isLoading"
    />

    <template #button-content>
      <span class="btn-inner">
        <Check :size="16" :stroke-width="2" />
        UPDATE USERNAME
      </span>
    </template>
  </BaseForm>
</template>

<style scoped>
.btn-inner {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
}
</style>
