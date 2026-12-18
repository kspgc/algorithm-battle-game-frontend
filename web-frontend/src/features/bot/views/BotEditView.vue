<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { botApi, type BotCreateRequest, type BotResponse } from '../api'
import PageLayout from '@/shared/layouts/PageLayout.vue'
import BasePanel from '@/shared/components/BasePanel.vue'
import StatusBanner from '@/shared/components/StatusBanner.vue'
import BotForm from '../components/BotForm.vue'

const route = useRoute()
const router = useRouter()

const bot = ref<BotResponse | null>(null)
const isLoading = ref(true)
const isSaving = ref(false)
const errorMessage = ref('')

const loadBot = async () => {
  const botId = Number(route.params.id)
  if (!Number.isInteger(botId) || botId <= 0) {
    errorMessage.value = '無效的 Bot ID'
    isLoading.value = false
    return
  }
  try {
    bot.value = await botApi.get(botId)
  } catch (err) {
    errorMessage.value = err instanceof Error ? err.message : '載入 Bot 失敗，請稍後再試'
  } finally {
    isLoading.value = false
  }
}

const handleSubmit = async (payload: BotCreateRequest) => {
  if (!bot.value || isSaving.value) return
  errorMessage.value = ''

  const changes: Partial<BotCreateRequest> = {}
  if (payload.name !== bot.value.name) changes.name = payload.name
  if (payload.language !== bot.value.language) changes.language = payload.language
  if (payload.source_code !== bot.value.source_code) changes.source_code = payload.source_code

  if (Object.keys(changes).length === 0) {
    router.push({ path: '/bots', query: { notice: 'no-changes' } })
    return
  }

  isSaving.value = true
  try {
    await botApi.update(bot.value.id, changes)
    router.push('/bots')
  } catch (err) {
    errorMessage.value = err instanceof Error ? err.message : '更新 Bot 失敗，請稍後再試'
  } finally {
    isSaving.value = false
  }
}

onMounted(loadBot)
</script>

<template>
  <PageLayout title="EDIT BOT" back-to="/bots" back-text="BACK TO BOTS">
    <div v-if="isLoading" class="state-text">LOADING...</div>

    <template v-else-if="bot">
      <BasePanel title="BOT CONFIG">
        <BotForm
          :initial-name="bot.name"
          :initial-language="bot.language"
          :initial-source-code="bot.source_code"
          submit-text="SAVE CHANGES"
          :loading="isSaving"
          :error-message="errorMessage"
          @submit="handleSubmit"
        />
      </BasePanel>
    </template>

    <StatusBanner v-else type="error" :message="errorMessage || 'Bot 不存在'" />
  </PageLayout>
</template>

<style scoped>
.state-text {
  font-family: var(--font-mono);
  font-size: 0.85rem;
  color: var(--text-secondary);
}
</style>
