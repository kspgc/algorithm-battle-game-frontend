<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { authApi } from '../api'
import BaseButton from '@/shared/components/BaseButton.vue'
import BaseInput from '@/shared/components/BaseInput.vue'
import StatusBanner from '@/shared/components/StatusBanner.vue'

const router = useRouter()

const userName = ref('')
const password = ref('')
const confirmPassword = ref('')
const isLoading = ref(false)
const errorMessage = ref('')

const USERNAME_REGEX = /^[a-zA-Z0-9_]{3,20}$/

const handleSubmit = async () => {
  if (isLoading.value) return
  errorMessage.value = ''

  const trimmedName = userName.value.trim()

  if (!USERNAME_REGEX.test(trimmedName)) {
    errorMessage.value = '帳號長度需為 3–20 碼，且僅允許英數字與底線 (_)'
    return
  }
  if (password.value.length < 8 || password.value.length > 128) {
    errorMessage.value = '密碼長度需為 8–128 碼'
    return
  }
  if (password.value !== confirmPassword.value) {
    errorMessage.value = '兩次輸入的密碼不一致'
    return
  }

  isLoading.value = true
  try {
    const createdUser = await authApi.register({
      user_name: trimmedName,
      password: password.value,
    })

    router.push({
      name: 'Login',
      query: { registered: '1', user_name: createdUser.user_name },
    })
  } catch (err) {
    errorMessage.value = err instanceof Error ? err.message : '註冊失敗，請稍後再試'
  } finally {
    isLoading.value = false
  }
}
</script>

<template>
  <form class="auth-form" @submit.prevent="handleSubmit">
    <StatusBanner type="error" :message="errorMessage" />

    <BaseInput
      id="reg-username"
      v-model="userName"
      label="USERNAME"
      placeholder="3-20 碼英數字或底線"
      autocomplete="username"
      required
      autofocus
      :disabled="isLoading"
    />

    <BaseInput
      id="reg-password"
      v-model="password"
      type="password"
      label="PASSWORD"
      placeholder="至少 8 碼密碼"
      autocomplete="new-password"
      required
      :disabled="isLoading"
    />

    <BaseInput
      id="reg-confirm"
      v-model="confirmPassword"
      type="password"
      label="CONFIRM PASSWORD"
      placeholder="再次輸入密碼"
      autocomplete="new-password"
      required
      :disabled="isLoading"
    />

    <BaseButton
      type="submit"
      block
      :loading="isLoading"
      loading-text="CREATING..."
      class="submit-btn"
    >
      REGISTER
    </BaseButton>
  </form>
</template>

<style scoped>
.auth-form {
  display: flex;
  flex-direction: column;
  gap: 1.25rem;
}

.submit-btn {
  margin-top: 0.5rem;
}
</style>
