<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { authApi } from '../api'
import { useAuthStore } from '@/shared/stores/auth'
import BaseButton from '@/shared/components/BaseButton.vue'
import BaseInput from '@/shared/components/BaseInput.vue'
import StatusBanner from '@/shared/components/StatusBanner.vue'

const router = useRouter()
const route = useRoute()
const authStore = useAuthStore()

const userName = ref('')
const password = ref('')
const isLoading = ref(false)
const errorMessage = ref('')
const infoMessage = ref('')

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
  isLoading.value = true

  try {
    const res = await authApi.login({
      user_name: userName.value.trim(),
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
  <form class="auth-form" @submit.prevent="handleSubmit">
    <StatusBanner type="info" :message="infoMessage" />
    <StatusBanner type="error" :message="errorMessage" />

    <BaseInput
      id="login-username"
      v-model="userName"
      label="USERNAME"
      placeholder="3-20 碼英數字或底線"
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
      placeholder="8-128 碼密碼"
      autocomplete="current-password"
      required
      :autofocus="Boolean(userName)"
      :disabled="isLoading"
    />

    <BaseButton
      type="submit"
      block
      :loading="isLoading"
      loading-text="LOGGING IN..."
      class="submit-btn"
    >
      LOGIN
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
