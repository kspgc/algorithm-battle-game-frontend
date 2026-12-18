<script setup lang="ts">
import { onMounted, ref, watch } from 'vue'
import { useRouter } from 'vue-router'
import { Plus, RefreshCw } from 'lucide-vue-next'
import { matchApi, type MatchStatus, type MatchSummary } from '../api'
import PageLayout from '@/shared/layouts/PageLayout.vue'
import BaseButton from '@/shared/components/BaseButton.vue'
import BasePanel from '@/shared/components/BasePanel.vue'
import StatusBanner from '@/shared/components/StatusBanner.vue'
import MatchListFilters from '../components/MatchListFilters.vue'
import MatchSummaryCard from '../components/MatchSummaryCard.vue'

const PAGE_LIMIT = 20

const router = useRouter()

const matches = ref<MatchSummary[]>([])
const total = ref(0)
const statusFilter = ref<MatchStatus | null>(null)
const mineOnly = ref(false)
const isLoading = ref(true)
const isLoadingMore = ref(false)
const errorMessage = ref('')

const loadMatches = async (offset: number) => {
  errorMessage.value = ''
  try {
    const res = await matchApi.list({
      limit: PAGE_LIMIT,
      offset,
      status: statusFilter.value ?? undefined,
      mine: mineOnly.value || undefined,
    })
    if (offset === 0) {
      matches.value = res.items
    } else {
      matches.value = [...matches.value, ...res.items]
    }
    total.value = res.total
  } catch (err) {
    errorMessage.value = err instanceof Error ? err.message : '載入對局列表失敗，請稍後再試'
  }
}

const reload = async () => {
  isLoading.value = true
  try {
    await loadMatches(0)
  } finally {
    isLoading.value = false
  }
}

const loadMore = async () => {
  if (isLoadingMore.value) return
  isLoadingMore.value = true
  try {
    await loadMatches(matches.value.length)
  } finally {
    isLoadingMore.value = false
  }
}

const handleCreate = () => {
  router.push('/matches/new')
}

watch([statusFilter, mineOnly], () => {
  void reload()
})

onMounted(async () => {
  await reload()
})
</script>

<template>
  <PageLayout title="MATCHES" max-width="820px">
    <template #actions>
      <div class="actions">
        <BaseButton variant="secondary" :disabled="isLoading" @click="reload">
          <span class="btn-inner">
            <RefreshCw :size="16" :stroke-width="1.75" />
            REFRESH
          </span>
        </BaseButton>
        <BaseButton @click="handleCreate">
          <span class="btn-inner">
            <Plus :size="16" :stroke-width="2" />
            NEW MATCH
          </span>
        </BaseButton>
      </div>
    </template>

    <MatchListFilters v-model:status="statusFilter" v-model:mine="mineOnly" />

    <StatusBanner type="error" :message="errorMessage" />

    <div v-if="isLoading" class="state-text">LOADING...</div>

    <template v-else>
      <div v-if="matches.length === 0" class="empty-state">
        <BasePanel title="NO MATCHES">
          <p class="empty-description">
            目前沒有符合條件的對局，建立一場新的對局來試試看吧。
          </p>
          <div class="empty-actions">
            <BaseButton @click="handleCreate">CREATE MATCH</BaseButton>
          </div>
        </BasePanel>
      </div>

      <template v-else>
        <div class="match-list">
          <MatchSummaryCard v-for="match in matches" :key="match.id" :match="match" />
        </div>

        <div class="list-footer">
          <span class="total-text">{{ matches.length }} / {{ total }}</span>
          <BaseButton
            v-if="matches.length < total"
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
.actions {
  display: flex;
  align-items: center;
  gap: 0.6rem;
}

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

.match-list {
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
