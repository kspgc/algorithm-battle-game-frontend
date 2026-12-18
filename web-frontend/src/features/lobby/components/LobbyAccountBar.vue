<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { LogOut, Settings } from 'lucide-vue-next'
import { useAuthStore } from '@/shared/stores/auth'
import BaseButton from '@/shared/components/BaseButton.vue'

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
  <div class="account-bar">
    <RouterLink to="/user" class="settings-link">
      <Settings :size="16" :stroke-width="1.75" />
      <span>SETTINGS</span>
    </RouterLink>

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
  </div>
</template>

<style scoped>
.account-bar {
  display: flex;
  align-items: center;
  gap: 0.75rem;
}

.settings-link {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
  font-family: var(--font-mono);
  font-size: 0.85rem;
  letter-spacing: 0.1em;
  color: var(--text-secondary);
  text-decoration: none;
}

.settings-link:hover {
  color: var(--text-primary);
}

.btn-inner {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
}
</style>
