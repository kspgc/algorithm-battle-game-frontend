<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { botApi, type BotSummary } from '@/features/bot/api'
import {
  PRESET_BOTS,
  getPresetBot,
  presetBotName,
  type PresetBotDefinition,
} from '@/features/bot/presets'
import { ApiError } from '@/shared/api/http'
import { matchApi, type MatchCreateRequest } from '../api'
import PageLayout from '@/shared/layouts/PageLayout.vue'
import BasePanel from '@/shared/components/BasePanel.vue'
import BaseButton from '@/shared/components/BaseButton.vue'
import StatusBanner from '@/shared/components/StatusBanner.vue'
import MatchCreateForm from '../components/MatchCreateForm.vue'

const router = useRouter()

const bots = ref<BotSummary[]>([])
const presetBots = PRESET_BOTS
const isLoadingBots = ref(true)
const isSubmitting = ref(false)
const loadError = ref('')
const submitError = ref('')

const loadBots = async () => {
  try {
    const botRes = await botApi.list({ limit: 100, offset: 0 })
    bots.value = botRes.items
  } catch (err) {
    loadError.value = err instanceof Error ? err.message : '載入 Bot 列表失敗，請稍後再試'
  } finally {
    isLoadingBots.value = false
  }
}

const ensurePresetBot = async (preset: PresetBotDefinition): Promise<number> => {
  const name = presetBotName(preset)
  const existing = bots.value.find(
    (bot) => bot.name === name && bot.language === preset.language
  )
  if (existing) return existing.id

  try {
    const created = await botApi.create({
      name,
      language: preset.language,
      source_code: preset.source_code,
    })
    bots.value = [created, ...bots.value]
    return created.id
  } catch (err) {
    if (err instanceof ApiError && err.status === 409) {
      const botRes = await botApi.list({ limit: 100, offset: 0 })
      bots.value = botRes.items
      const found = botRes.items.find(
        (bot) => bot.name === name && bot.language === preset.language
      )
      if (found) return found.id
    }
    throw err
  }
}

const resolveBotSelection = async (botId: number): Promise<number> => {
  if (botId >= 0) return botId
  const preset = getPresetBot(botId)
  if (!preset) throw new Error('找不到選取的預設 Bot')
  return ensurePresetBot(preset)
}

const handleSubmit = async (payload: MatchCreateRequest) => {
  if (isSubmitting.value) return
  submitError.value = ''
  isSubmitting.value = true
  try {
    const playerOneBotId = await resolveBotSelection(payload.player_one_bot_id)
    const playerTwoBotId = await resolveBotSelection(payload.player_two_bot_id)
    const created = await matchApi.create({
      ...payload,
      player_one_bot_id: playerOneBotId,
      player_two_bot_id: playerTwoBotId,
    })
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
