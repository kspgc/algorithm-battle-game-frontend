<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { authApi } from '../api'
import { useAuthStore } from '@/shared/stores/auth'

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
  <main class="auth-container">
    <div class="auth-box">
      <div class="auth-header">
        <RouterLink to="/" class="back-link">&lt; HOME</RouterLink>
        <h1 class="auth-title">LOGIN</h1>
      </div>

      <form class="auth-form" @submit.prevent="handleSubmit">
        <div v-if="infoMessage" class="info-banner" role="status">
          {{ infoMessage }}
        </div>

        <div v-if="errorMessage" class="error-banner" role="alert">
          {{ errorMessage }}
        </div>

        <div class="field">
          <label for="user_name">USERNAME</label>
          <input
            id="user_name"
            v-model="userName"
            type="text"
            required
            :autofocus="!userName"
            autocomplete="username"
            :disabled="isLoading"
            placeholder="3-20 碼英數字或底線"
          />
        </div>

        <div class="field">
          <label for="password">PASSWORD</label>
          <input
            id="password"
            v-model="password"
            type="password"
            required
            :autofocus="Boolean(userName)"
            autocomplete="current-password"
            :disabled="isLoading"
            placeholder="8-128 碼密碼"
          />
        </div>

        <button type="submit" class="btn-submit" :disabled="isLoading">
          {{ isLoading ? 'LOGGING IN...' : 'LOGIN' }}
        </button>
      </form>

      <div class="auth-footer">
        <span>還沒有帳號？</span>
        <RouterLink to="/register" class="switch-link">前往註冊 (REGISTER)</RouterLink>
      </div>
    </div>
  </main>
</template>

<style scoped>
.auth-container {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 2rem;
}

.auth-box {
  width: 100%;
  max-width: 420px;
  padding: 2.5rem;
  border: 1px solid var(--border-subtle);
  background-color: var(--bg-secondary);
}

.auth-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 2rem;
}

.back-link {
  font-family: var(--font-mono);
  font-size: 0.8rem;
  color: var(--text-secondary);
  text-decoration: none;
}

.back-link:hover {
  color: var(--text-primary);
}

.auth-title {
  font-family: var(--font-mono);
  font-size: 1.25rem;
  letter-spacing: 0.1em;
}

.auth-form {
  display: flex;
  flex-direction: column;
  gap: 1.25rem;
}

.info-banner {
  padding: 0.75rem 1rem;
  border: 1px solid var(--text-primary);
  background-color: rgba(250, 250, 250, 0.08);
  color: var(--text-primary);
  font-size: 0.875rem;
}

.error-banner {
  padding: 0.75rem 1rem;
  border: 1px solid #ef4444;
  background-color: rgba(239, 68, 68, 0.1);
  color: #fca5a5;
  font-size: 0.875rem;
}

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

.field input {
  padding: 0.75rem 0.85rem;
  background-color: var(--bg-primary);
  border: 1px solid var(--border-subtle);
  color: var(--text-primary);
  font-family: var(--font-mono);
  font-size: 0.95rem;
  outline: none;
}

.field input:focus {
  border-color: var(--text-primary);
}

.field input:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

.btn-submit {
  margin-top: 0.5rem;
  padding: 0.85rem;
  font-family: var(--font-mono);
  font-weight: 600;
  letter-spacing: 0.1em;
  background-color: var(--text-primary);
  color: var(--bg-primary);
  border: 1px solid var(--text-primary);
  cursor: pointer;
}

.btn-submit:hover:not(:disabled) {
  background-color: transparent;
  color: var(--text-primary);
}

.btn-submit:disabled {
  opacity: 0.5;
  cursor: wait;
}

.auth-footer {
  margin-top: 1.75rem;
  padding-top: 1.25rem;
  border-top: 1px solid var(--border-subtle);
  display: flex;
  justify-content: space-between;
  font-size: 0.85rem;
  color: var(--text-secondary);
}

.switch-link {
  font-family: var(--font-mono);
  color: var(--text-primary);
  text-decoration: underline;
}
</style>
