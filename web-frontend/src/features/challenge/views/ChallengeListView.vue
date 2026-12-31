<script setup lang="ts">
import { computed, onMounted, ref, watch } from 'vue'
import { useRouter } from 'vue-router'
import { Plus, RefreshCw, Swords, Trophy } from 'lucide-vue-next'
import { botApi, type BotSummary } from '@/features/bot/api'
import { formatLanguage } from '@/features/bot/languages'
import { challengeApi, type SharedBot, type SharedBotSort } from '../api'
import PageLayout from '@/shared/layouts/PageLayout.vue'
import BaseButton from '@/shared/components/BaseButton.vue'
import BaseForm from '@/shared/components/BaseForm.vue'
import BaseInput from '@/shared/components/BaseInput.vue'
import BasePanel from '@/shared/components/BasePanel.vue'
import BaseSelect from '@/shared/components/BaseSelect.vue'
import StatusBanner from '@/shared/components/StatusBanner.vue'

const PAGE_LIMIT = 20
const INT64_MIN = -9223372036854775808n
const INT64_MAX = 9223372036854775807n

const router = useRouter()

const sharedBots = ref<SharedBot[]>([])
const total = ref(0)
const languageFilter = ref('')
const sort = ref<string>('latest')
const isLoading = ref(true)
const isLoadingMore = ref(false)
const listError = ref('')

const myBots = ref<BotSummary[]>([])
const isLoadingBots = ref(true)
const botsError = ref('')

const selectedShared = ref<SharedBot | null>(null)
const selectedBotId = ref('')
const seed = ref('')
const validationError = ref('')
const challengeError = ref('')
const isChallenging = ref(false)

const languageOptions = [
  { value: '', label: 'ALL LANGUAGES' },
  { value: 'python', label: 'PYTHON' },
  { value: 'cpp', label: 'C++' },
  { value: 'javascript', label: 'JAVASCRIPT' },
  { value: 'rust', label: 'RUST' },
]

const sortOptions = [
  { value: 'latest', label: 'LATEST' },
  { value: 'popular', label: 'MOST BATTLED' },
]

const botOptions = computed(() => [
  { value: '', label: 'SELECT A BOT', disabled: true },
  ...myBots.value.map((bot) => ({
    value: String(bot.id),
    label: `${bot.name} (#${bot.id})`,
  })),
])

const loadShared = async (offset: number) => {
  listError.value = ''
  try {
    const res = await challengeApi.list({
      limit: PAGE_LIMIT,
      offset,
      language: languageFilter.value ? (languageFilter.value as SharedBot['language']) : undefined,
      sort: sort.value as SharedBotSort,
    })
    if (offset === 0) {
      sharedBots.value = res.items
    } else {
      sharedBots.value = [...sharedBots.value, ...res.items]
    }
    total.value = res.total
  } catch (err) {
    listError.value = err instanceof Error ? err.message : '載入挑戰區失敗，請稍後再試'
  }
}

const reloadShared = async () => {
  isLoading.value = true
  try {
    await loadShared(0)
  } finally {
    isLoading.value = false
  }
}

const loadMore = async () => {
  if (isLoadingMore.value) return
  isLoadingMore.value = true
  try {
    await loadShared(sharedBots.value.length)
  } finally {
    isLoadingMore.value = false
  }
}

const loadMyBots = async () => {
  botsError.value = ''
  try {
    const res = await botApi.list({ limit: 100, offset: 0 })
    myBots.value = res.items
  } catch (err) {
    botsError.value = err instanceof Error ? err.message : '載入我的 Bot 列表失敗'
  } finally {
    isLoadingBots.value = false
  }
}

const openChallenge = (sharedBot: SharedBot) => {
  selectedShared.value = sharedBot
  selectedBotId.value = ''
  seed.value = ''
  validationError.value = ''
  challengeError.value = ''
}

const cancelChallenge = () => {
  selectedShared.value = null
  validationError.value = ''
  challengeError.value = ''
}

const handleChallengeSubmit = async () => {
  if (isChallenging.value || !selectedShared.value) return
  validationError.value = ''
  challengeError.value = ''

  if (!selectedBotId.value) {
    validationError.value = '請選擇要出戰的 Bot'
    return
  }

  const trimmedSeed = seed.value.trim()
  let parsedSeed: number | undefined
  if (trimmedSeed !== '') {
    if (!/^-?\d+$/.test(trimmedSeed)) {
      validationError.value = 'Seed 必須是整數'
      return
    }
    const bigSeed = BigInt(trimmedSeed)
    if (bigSeed < INT64_MIN || bigSeed > INT64_MAX) {
      validationError.value = 'Seed 超出 int64 範圍'
      return
    }
    parsedSeed = Number(bigSeed)
  }

  isChallenging.value = true
  try {
    const created = await challengeApi.challenge(selectedShared.value.id, {
      player_one_bot_id: Number(selectedBotId.value),
      ...(parsedSeed !== undefined ? { seed: parsedSeed } : {}),
    })
    router.push(`/matches/${created.id}`)
  } catch (err) {
    challengeError.value = err instanceof Error ? err.message : '建立挑戰失敗，請稍後再試'
  } finally {
    isChallenging.value = false
  }
}

const goCreateBot = () => {
  router.push('/bots/new')
}

watch([languageFilter, sort], () => {
  void reloadShared()
})

onMounted(async () => {
  await Promise.all([reloadShared(), loadMyBots()])
})
</script>

<template>
  <PageLayout title="CHALLENGE ZONE" max-width="840px">
    <template #actions>
      <BaseButton variant="secondary" :disabled="isLoading" @click="reloadShared">
        <span class="btn-inner">
          <RefreshCw :size="16" :stroke-width="1.75" />
          REFRESH
        </span>
      </BaseButton>
    </template>

    <BasePanel v-if="selectedShared" :title="`CHALLENGE ${selectedShared.bot_name.toUpperCase()}`">
      <div class="opponent-summary">
        <span class="opponent-name">{{ selectedShared.bot_name }}</span>
        <span class="opponent-meta">
          BY {{ selectedShared.owner_name }} · {{ formatLanguage(selectedShared.language) }} ·
          BATTLED {{ selectedShared.battle_count }} TIMES
        </span>
      </div>

      <div v-if="isLoadingBots" class="state-text">LOADING...</div>

      <template v-else>
        <StatusBanner type="error" :message="botsError" />

        <div v-if="myBots.length === 0" class="empty-bots">
          <p class="empty-description">你需要先建立至少一個 Bot 才能挑戰。</p>
          <BaseButton @click="goCreateBot">
            <span class="btn-inner">
              <Plus :size="16" :stroke-width="2" />
              CREATE BOT
            </span>
          </BaseButton>
        </div>

        <BaseForm
          v-else
          submit-text="START MATCH"
          loading-text="CREATING..."
          :loading="isChallenging"
          :error-message="validationError || challengeError"
          @submit="handleChallengeSubmit"
        >
          <BaseSelect
            id="challenge-bot"
            v-model="selectedBotId"
            label="YOUR BOT (PLAYER ONE)"
            :options="botOptions"
            :disabled="isChallenging"
          />
          <BaseInput
            id="challenge-seed"
            v-model="seed"
            label="SEED (OPTIONAL)"
            placeholder="Leave empty to let the platform choose"
            :disabled="isChallenging"
          />
        </BaseForm>
      </template>

      <div class="panel-actions">
        <BaseButton variant="secondary" :disabled="isChallenging" @click="cancelChallenge">
          CANCEL
        </BaseButton>
      </div>
    </BasePanel>

    <div class="filters">
      <BaseSelect
        id="challenge-language-filter"
        v-model="languageFilter"
        label="LANGUAGE"
        :options="languageOptions"
      />
      <BaseSelect
        id="challenge-sort"
        v-model="sort"
        label="SORT"
        :options="sortOptions"
      />
    </div>

    <StatusBanner type="error" :message="listError" />

    <div v-if="isLoading" class="state-text">LOADING...</div>

    <template v-else>
      <div v-if="sharedBots.length === 0" class="empty-state">
        <BasePanel title="NO SHARED BOTS">
          <p class="empty-description">
            挑戰區目前沒有符合條件的公開 Bot。你可以從「MY BOTS」把自己的 Bot 發佈上來。
          </p>
        </BasePanel>
      </div>

      <template v-else>
        <div class="shared-list">
          <article v-for="shared in sharedBots" :key="shared.id" class="shared-card">
            <div class="shared-info">
              <h2 class="shared-name">{{ shared.bot_name }}</h2>
              <div class="shared-meta">
                <span class="language-badge">{{ formatLanguage(shared.language) }}</span>
                <span class="owner-name">BY {{ shared.owner_name }}</span>
                <span class="battle-count">
                  <Trophy :size="13" :stroke-width="1.75" />
                  {{ shared.battle_count }} BATTLES
                </span>
              </div>
            </div>

            <BaseButton variant="secondary" @click="openChallenge(shared)">
              <span class="btn-inner">
                <Swords :size="15" :stroke-width="1.75" />
                CHALLENGE
              </span>
            </BaseButton>
          </article>
        </div>

        <div class="list-footer">
          <span class="total-text">{{ sharedBots.length }} / {{ total }}</span>
          <BaseButton
            v-if="sharedBots.length < total"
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

.filters {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 1rem;
}

.opponent-summary {
  display: flex;
  flex-direction: column;
  gap: 0.35rem;
  margin-bottom: 1.5rem;
}

.opponent-name {
  font-family: var(--font-mono);
  font-size: 1rem;
  font-weight: 600;
  color: var(--text-primary);
}

.opponent-meta {
  font-family: var(--font-mono);
  font-size: 0.7rem;
  letter-spacing: 0.05em;
  color: var(--text-secondary);
}

.empty-bots {
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  gap: 1rem;
}

.empty-description {
  font-size: 0.9rem;
  line-height: 1.6;
  color: var(--text-secondary);
}

.panel-actions {
  display: flex;
  justify-content: flex-start;
  margin-top: 1rem;
}

.shared-list {
  display: flex;
  flex-direction: column;
  gap: 0.75rem;
}

.shared-card {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 1.5rem;
  padding: 1.5rem;
  border: 1px solid var(--border-subtle);
  background-color: var(--bg-secondary);
}

.shared-info {
  display: flex;
  flex-direction: column;
  gap: 0.6rem;
  min-width: 0;
}

.shared-name {
  font-family: var(--font-mono);
  font-size: 1rem;
  font-weight: 600;
  color: var(--text-primary);
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.shared-meta {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  flex-wrap: wrap;
}

.language-badge {
  font-family: var(--font-mono);
  font-size: 0.7rem;
  letter-spacing: 0.08em;
  padding: 0.2rem 0.45rem;
  border: 1px solid var(--border-subtle);
  color: var(--text-primary);
}

.owner-name,
.battle-count {
  display: inline-flex;
  align-items: center;
  gap: 0.3rem;
  font-family: var(--font-mono);
  font-size: 0.7rem;
  letter-spacing: 0.05em;
  color: var(--text-secondary);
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
