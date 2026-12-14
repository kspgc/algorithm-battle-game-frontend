<script setup lang="ts">
import { onMounted } from 'vue'
import { User } from 'lucide-vue-next'
import { authApi } from '@/features/auth/api'
import { useAuthStore } from '@/shared/stores/auth'
import BasePanel from '@/shared/components/BasePanel.vue'
import UserMetaCard from './UserMetaCard.vue'
import UpdateUsernameForm from './UpdateUsernameForm.vue'

const authStore = useAuthStore()

onMounted(async () => {
  try {
    const latestUser = await authApi.getMe()
    authStore.updateUser(latestUser)
  } catch {
    // 若 token 過期由 http.ts 處理
  }
})
</script>

<template>
  <BasePanel title="PROFILE // 個人資料" :icon="User">
    <UserMetaCard v-if="authStore.user" :user="authStore.user" />
    <UpdateUsernameForm />
  </BasePanel>
</template>
