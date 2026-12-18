<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { botApi, type BotCreateRequest } from '../api'
import PageLayout from '@/shared/layouts/PageLayout.vue'
import BasePanel from '@/shared/components/BasePanel.vue'
import BotForm from '../components/BotForm.vue'

const router = useRouter()

const isLoading = ref(false)
const errorMessage = ref('')

const handleSubmit = async (payload: BotCreateRequest) => {
  if (isLoading.value) return
  errorMessage.value = ''
  isLoading.value = true
  try {
    await botApi.create(payload)
    router.push('/bots')
  } catch (err) {
    errorMessage.value = err instanceof Error ? err.message : '建立 Bot 失敗，請稍後再試'
  } finally {
    isLoading.value = false
  }
}
</script>

<template>
  <PageLayout title="NEW BOT" back-to="/bots" back-text="BACK TO BOTS">
    <BasePanel title="BOT CONFIG">
      <BotForm
        submit-text="CREATE BOT"
        loading-text="CREATING..."
        :loading="isLoading"
        :error-message="errorMessage"
        @submit="handleSubmit"
      />
    </BasePanel>
  </PageLayout>
</template>
