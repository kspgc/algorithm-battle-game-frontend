<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { LogOut } from 'lucide-vue-next'
import { useAuthStore } from '@/shared/stores/auth'
import PageLayout from '@/shared/layouts/PageLayout.vue'
import BaseButton from '@/shared/components/BaseButton.vue'
import UserProfileSection from '../components/UserProfileSection.vue'
import UpdatePasswordForm from '../components/UpdatePasswordForm.vue'
import PromoteUserSection from '../components/PromoteUserSection.vue'

const router = useRouter()
const authStore = useAuthStore()
const isLoggingOut = ref(false)

const handleLogout = async () => {
  if (isLoggingOut.value) return
  isLoggingOut.value = true
  await authStore.logout()
  router.push('/login')
}
</script>

<template>
  <PageLayout title="USER SETTINGS">
    <template #actions>
      <BaseButton
        variant="secondary"
        :loading="isLoggingOut"
        loading-text="LOGGING OUT..."
        @click="handleLogout"
      >
        <span class="btn-inner">
          <LogOut :size="16" :stroke-width="1.75" />
          LOGOUT
        </span>
      </BaseButton>
    </template>

    <UserProfileSection />
    <UpdatePasswordForm />
    <PromoteUserSection v-if="authStore.isAdmin" />
  </PageLayout>
</template>

<style scoped>
.btn-inner {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
}
</style>
