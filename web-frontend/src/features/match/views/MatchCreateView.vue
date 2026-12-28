<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { botApi, type BotSummary, type PresetBotSummary } from '@/features/bot/api'
import { matchApi, type MatchCreateRequest } from '../api'
import PageLayout from '@/shared/layouts/PageLayout.vue'
import BasePanel from '@/shared/components/BasePanel.vue'
import BaseButton from '@/shared/components/BaseButton.vue'
import StatusBanner from '@/shared/components/StatusBanner.vue'
import MatchCreateForm from '../components/MatchCreateForm.vue'

const router = useRouter()

const bots = ref<BotSummary[]>([])
const presetBots = ref<PresetBotSummary[]>([])
const isLoadingBots = ref(true)
const isSubmitting = ref(false)
const loadError = ref('')
const submitError = ref('')

const loadBots = async () => {
  const [botResult, presetResult] = await Promise.allSettled([
    botApi.list({ limit: 100, offset: 0 }),
    botApi.listPresets(),
  ])

  if (botResult.status === 'fulfilled') {
    bots.value = botResult.value.items
  } else {
    const err = botResult.reason
    loadError.value = err instanceof Error ? err.message : '載入 Bot 列表失敗，請稍後再試'
  }

  if (presetResult.status === 'fulfilled') {
    presetBots.value = presetResult.value.items
  } else {
    presetBots.value = []
  }

  isLoadingBots.value = false
}

const handleSubmit = async (payload: MatchCreateRequest) => {
  if (isSubmitting.value) return
  submitError.value = ''
  isSubmitting.value = true
  try {
    const created = await matchApi.create(payload)
    router.push(`/matches/${created.id}`)
  } catch (err) {
    submitError.value = err instanceof Error ? err.message : '建立對局失敗，請稍後再試'
  } finally {
    isSubmitting.value = false
  }
}

const goCreateBot = () => {
  router.push('/bots/new')
}

onMounted(loadBots)
</script>

<template>
  <PageLayout title="NEW MATCH" back-to="/matches" back-text="BACK TO MATCHES">
    <div v-if="isLoadingBots" class="state-text">LOADING...</div>

    <template v-else>
      <StatusBanner type="error" :message="loadError" />

      <BasePanel v-if="bots.length === 0 && presetBots.length === 0" title="NO BOTS AVAILABLE">
        <p class="empty-description">你需要先建立至少一個 Bot 才能開始對局。</p>
        <BaseButton @click="goCreateBot">CREATE BOT</BaseButton>
      </BasePanel>

      <BasePanel v-else title="MATCH CONFIG">
        <MatchCreateForm
          :bots="bots"
          :preset-bots="presetBots"
          :loading="isSubmitting"
          :error-message="submitError"
          @submit="handleSubmit"
        />
      </BasePanel>
    </template>
  </PageLayout>
</template>

<style scoped>
.state-text {
  font-family: var(--font-mono);
  font-size: 0.85rem;
  color: var(--text-secondary);
}

.empty-description {
  font-size: 0.9rem;
  line-height: 1.6;
  color: var(--text-secondary);
  margin-bottom: 1.5rem;
}
</style>
