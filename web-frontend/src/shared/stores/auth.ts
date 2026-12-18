import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { authApi, type UserResponse } from '@/features/auth/api'

export const useAuthStore = defineStore('auth', () => {
  const token = ref<string | null>(localStorage.getItem('access_token'))
  const user = ref<UserResponse | null>(
    JSON.parse(localStorage.getItem('user') || 'null')
  )

  const isAuthenticated = computed(() => Boolean(token.value && user.value))
  const isAdmin = computed(() => user.value?.role === 'admin')
  const isOperator = computed(() =>
    user.value?.role === 'operator' || user.value?.role === 'admin'
  )

  function setAuth(newToken: string, newUser: UserResponse) {
    token.value = newToken
    user.value = newUser
    localStorage.setItem('access_token', newToken)
    localStorage.setItem('user', JSON.stringify(newUser))
  }

  function updateUser(updatedUser: UserResponse) {
    user.value = updatedUser
    localStorage.setItem('user', JSON.stringify(updatedUser))
  }

  function clearAuth() {
    token.value = null
    user.value = null
    localStorage.removeItem('access_token')
    localStorage.removeItem('user')
  }

  async function logout() {
    try {
      await authApi.logout()
    } catch {
      // 網路失敗也須保證前端狀態有被清除
    } finally {
      clearAuth()
    }
  }

  return {
    token,
    user,
    isAuthenticated,
    isAdmin,
    isOperator,
    setAuth,
    updateUser,
    clearAuth,
    logout,
  }
})
