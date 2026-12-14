<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { authApi } from '../api'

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
  <main class="auth-container">
    <div class="auth-box">
      <div class="auth-header">
        <RouterLink to="/" class="back-link">&lt; HOME</RouterLink>
        <h1 class="auth-title">REGISTER</h1>
      </div>

      <form class="auth-form" @submit.prevent="handleSubmit">
        <div v-if="errorMessage" class="error-banner" role="alert">
          {{ errorMessage }}
        </div>

        <div class="field">
          <label for="reg-username">USERNAME</label>
          <input
            id="reg-username"
            v-model="userName"
            type="text"
            required
            autofocus
            autocomplete="username"
            :disabled="isLoading"
            placeholder="3-20 碼英數字或底線"
          />
        </div>

        <div class="field">
          <label for="reg-password">PASSWORD</label>
          <input
            id="reg-password"
            v-model="password"
            type="password"
            required
            autocomplete="new-password"
            :disabled="isLoading"
            placeholder="至少 8 碼密碼"
          />
        </div>

        <div class="field">
          <label for="reg-confirm">CONFIRM PASSWORD</label>
          <input
            id="reg-confirm"
            v-model="confirmPassword"
            type="password"
            required
            autocomplete="new-password"
            :disabled="isLoading"
            placeholder="再次輸入密碼"
          />
        </div>

        <button type="submit" class="btn-submit" :disabled="isLoading">
          {{ isLoading ? 'CREATING...' : 'REGISTER' }}
        </button>
      </form>

      <div class="auth-footer">
        <span>已經有帳號？</span>
        <RouterLink to="/login" class="switch-link">返回登入 (LOGIN)</RouterLink>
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
