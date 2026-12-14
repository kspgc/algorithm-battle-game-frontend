<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { authApi } from '../api'
import { useAuthStore } from '@/shared/stores/auth'
import BaseForm from '@/shared/components/BaseForm.vue'
import BaseInput from '@/shared/components/BaseInput.vue'

const router = useRouter()
const route = useRoute()
const authStore = useAuthStore()

const userName = ref('')
const password = ref('')
const isLoading = ref(false)
const errorMessage = ref('')
const infoMessage = ref('')

const USERNAME_REGEX = /^[a-zA-Z0-9_]{3,20}$/

onMounted(() => {
  if (route.query.registered === '1') {
    infoMessage.value = '註冊成功，請輸入密碼登入'
    if (typeof route.query.user_name === 'string') {
      userName.value = route.query.user_name
    }
  }
})

const handleSubmit = async () => {
  if (isLoading.value) return
  errorMessage.value = ''
  infoMessage.value = ''

  const trimmedName = userName.value.trim()
  if (!trimmedName) {
    errorMessage.value = '請輸入使用者名稱'
    return
  }
  if (!USERNAME_REGEX.test(trimmedName)) {
    errorMessage.value = '帳號格式不符（需為 3-20 碼英數字或底線）'
    return
  }
  if (!password.value) {
    errorMessage.value = '請輸入密碼'
    return
  }
  if (password.value.length < 8 || password.value.length > 128) {
    errorMessage.value = '密碼長度需介於 8-128 碼'
    return
  }

  isLoading.value = true
  try {
    const res = await authApi.login({
      user_name: trimmedName,
      password: password.value,
    })
    authStore.setAuth(res.access_token, res.user)

    const redirect = (route.query.redirect as string) || '/lobby'
    router.push(redirect)
  } catch (err) {
    errorMessage.value = err instanceof Error ? err.message : '登入失敗，請稍後再試'
  } finally {
    isLoading.value = false
  }
}
</script>

<template>
  <BaseForm
    submit-text="LOGIN"
    loading-text="LOGGING IN..."
    :button-block="true"
    :loading="isLoading"
    :error-message="errorMessage"
    :info-message="infoMessage"
    @submit="handleSubmit"
  >
    <BaseInput
      id="login-username"
      v-model="userName"
      label="USERNAME"
      placeholder="3–20 chars (a-z, 0-9, _)"
      autocomplete="username"
      required
      :autofocus="!userName"
      :disabled="isLoading"
    />

    <BaseInput
      id="login-password"
      v-model="password"
      type="password"
      label="PASSWORD"
      placeholder="Min. 8 characters"
      autocomplete="current-password"
      required
      :autofocus="Boolean(userName)"
      :disabled="isLoading"
    />
  </BaseForm>
</template>
