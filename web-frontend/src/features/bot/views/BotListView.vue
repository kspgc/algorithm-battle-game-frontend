<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { Plus } from 'lucide-vue-next'
import { botApi, type BotSummary } from '../api'
import { challengeApi, type SharedBot } from '@/features/challenge/api'
import PageLayout from '@/shared/layouts/PageLayout.vue'
import BaseButton from '@/shared/components/BaseButton.vue'
import BasePanel from '@/shared/components/BasePanel.vue'
import StatusBanner from '@/shared/components/StatusBanner.vue'
import BotListCard from '../components/BotListCard.vue'

const PAGE_LIMIT = 50

const route = useRoute()
const router = useRouter()

const bots = ref<BotSummary[]>([])
const total = ref(0)
const sharedIdByBotId = ref<Record<number, number>>({})
const isLoading = ref(true)
const isLoadingMore = ref(false)
const errorMessage = ref('')
const infoMessage = ref(route.query.notice === 'no-changes' ? '沒有欄位變更，已返回列表' : '')

const loadBots = async (offset: number) => {
  errorMessage.value = ''
  try {
    const res = await botApi.list({ limit: PAGE_LIMIT, offset })
    if (offset === 0) {
      bots.value = res.items
    } else {
      bots.value = [...bots.value, ...res.items]
    }
    total.value = res.total
  } catch (err) {
    errorMessage.value = err instanceof Error ? err.message : '載入 Bot 列表失敗，請稍後再試'
  }
}

const loadMore = async () => {
  if (isLoadingMore.value) return
  isLoadingMore.value = true
  try {
    await loadBots(bots.value.length)
  } finally {
    isLoadingMore.value = false
  }
}

const handleCreate = () => {
  router.push('/bots/new')
}

const handleDeleted = (botId: number) => {
  bots.value = bots.value.filter((bot) => bot.id !== botId)
  total.value = Math.max(0, total.value - 1)
}

const handleDeleteError = (message: string) => {
  errorMessage.value = message
}

const loadMyShares = async () => {
  try {
    const res = await challengeApi.list({ mine: true, limit: 100, offset: 0 })
    sharedIdByBotId.value = Object.fromEntries(
      res.items.map((shared) => [shared.bot_id, shared.id])
    )
  } catch {
    // 讀取發佈狀態失敗時仍可使用 Bot 列表，發佈按鈕會以未發佈狀態顯示
  }
}

const handlePublished = (shared: SharedBot) => {
  sharedIdByBotId.value = {
    ...sharedIdByBotId.value,
    [shared.bot_id]: shared.id,
  }
}

const handleUnpublished = (botId: number) => {
  const next = { ...sharedIdByBotId.value }
  delete next[botId]
  sharedIdByBotId.value = next
}

onMounted(async () => {
  await Promise.all([loadBots(0), loadMyShares()])
  isLoading.value = false
})
</script>

<template>
  <PageLayout title="MY BOTS" max-width="780px">
    <template #actions>
      <BaseButton @click="handleCreate">
        <span class="btn-inner">
          <Plus :size="16" :stroke-width="2" />
          NEW BOT
        </span>
      </BaseButton>
    </template>

    <StatusBanner type="error" :message="errorMessage" />
    <StatusBanner type="info" :message="infoMessage" />

    <div v-if="isLoading" class="state-text">LOADING...</div>

    <template v-else>
      <div v-if="bots.length === 0" class="empty-state">
        <BasePanel title="NO BOTS YET">
          <p class="empty-description">建立你的第一個 Bot，之後就可以用它參加對局。</p>
          <div class="empty-actions">
            <BaseButton @click="handleCreate">CREATE BOT</BaseButton>
          </div>
        </BasePanel>
      </div>

      <template v-else>
        <div class="bot-list">
          <BotListCard
            v-for="bot in bots"
            :key="bot.id"
            :bot="bot"
            :shared-id="sharedIdByBotId[bot.id] ?? null"
            @deleted="handleDeleted"
            @published="handlePublished"
            @unpublished="handleUnpublished"
            @error="handleDeleteError"
          />
        </div>

        <div class="list-footer">
          <span class="total-text">{{ bots.length }} / {{ total }}</span>
          <BaseButton
            v-if="bots.length < total"
            variant="secondary"
            :loading="isLoadingMore"
            loading-text="LOADING..."
            @click="loadMore"
          >
            LOAD MORE
          </BaseButton>
        </div>
      </template>
    </template>
  </PageLayout>
</template>

<style scoped>
.btn-inner {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
}

.state-text {
  font-family: var(--font-mono);
  font-size: 0.85rem;
  color: var(--text-secondary);
}

.bot-list {
  display: flex;
  flex-direction: column;
  gap: 0.75rem;
}

.empty-description {
  font-size: 0.9rem;
  line-height: 1.6;
  color: var(--text-secondary);
  margin-bottom: 1.5rem;
}

.empty-actions {
  display: flex;
  justify-content: flex-start;
}

.list-footer {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 1rem;
}

.total-text {
  font-family: var(--font-mono);
  font-size: 0.75rem;
  letter-spacing: 0.08em;
  color: var(--text-secondary);
}
</style>
