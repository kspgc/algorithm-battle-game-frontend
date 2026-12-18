<script setup lang="ts">
import { computed, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { RotateCcw } from 'lucide-vue-next'
import type { Winner } from '../api'
import { useMatchPolling } from '../composables/useMatchPolling'
import PageLayout from '@/shared/layouts/PageLayout.vue'
import BasePanel from '@/shared/components/BasePanel.vue'
import BaseButton from '@/shared/components/BaseButton.vue'
import StatusBanner from '@/shared/components/StatusBanner.vue'
import MatchStatusBadge from '../components/MatchStatusBadge.vue'
import PlayerCard from '../components/PlayerCard.vue'
import GameSummaryList from '../components/GameSummaryList.vue'

const route = useRoute()
const router = useRouter()

const matchId = String(route.params.id)
const { match, error, isPolling, start, stop } = useMatchPolling(matchId)

const isPending = computed(
  () => match.value?.status === 'queued' || match.value?.status === 'running'
)

const togglePolling = () => {
  if (isPolling.value) {
    stop()
  } else {
    start()
  }
}

const hasReplay = computed(
  () => match.value?.status === 'finished' && match.value.games.some((game) => game.has_replay)
)

const formatWinner = (winner: Winner | null) => {
  if (!winner) return '—'
  if (winner === 'draw') return 'DRAW'
  return winner === 'player_one' ? 'PLAYER ONE' : 'PLAYER TWO'
}

const formatTime = (value: string | null) => {
  if (!value) return '—'
  return new Date(value).toLocaleString()
}

const goReplay = () => {
  router.push(`/matches/${matchId}/replay`)
}

onMounted(start)
</script>

<template>
  <PageLayout title="MATCH DETAIL" back-to="/matches" back-text="BACK TO MATCHES" max-width="780px">
    <template v-if="isPending" #actions>
      <BaseButton variant="secondary" @click="togglePolling">
        {{ isPolling ? 'STOP POLLING' : 'RESUME POLLING' }}
      </BaseButton>
    </template>

    <div v-if="!match && !error" class="state-text">LOADING...</div>

    <StatusBanner type="error" :message="error" />

    <template v-if="match">
      <BasePanel title="OVERVIEW">
        <div class="overview-head">
          <MatchStatusBadge :status="match.status" />
          <span v-if="isPolling" class="polling-tag">POLLING EVERY 1.5s</span>
        </div>

        <div class="info-grid">
          <div class="info-item">
            <span class="info-label">GAME TYPE</span>
            <span class="info-value">{{ match.game_type.toUpperCase() }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">SEED</span>
            <span class="info-value">{{ match.seed }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">CREATED</span>
            <span class="info-value">{{ formatTime(match.created_at) }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">STARTED</span>
            <span class="info-value">{{ formatTime(match.started_at) }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">FINISHED</span>
            <span class="info-value">{{ formatTime(match.finished_at) }}</span>
          </div>
        </div>
      </BasePanel>

      <div class="players-grid">
        <PlayerCard :player="match.player_one" label="PLAYER ONE" />
        <PlayerCard :player="match.player_two" label="PLAYER TWO" />
      </div>

      <StatusBanner
        v-if="match.status === 'failed'"
        type="error"
        :message="match.error_message || '對局失敗'"
      />

      <template v-if="match.status === 'finished'">
        <BasePanel title="RESULT">
          <div class="result-summary">
            <div class="result-item">
              <span class="info-label">WINNER</span>
              <span class="result-value">{{ formatWinner(match.winner) }}</span>
            </div>
            <div class="result-item">
              <span class="info-label">TOTAL SCORE</span>
              <span class="result-value">
                {{ match.player_one_total_score ?? '—' }} :
                {{ match.player_two_total_score ?? '—' }}
              </span>
            </div>
          </div>

          <div v-if="hasReplay" class="result-actions">
            <BaseButton @click="goReplay">
              <span class="btn-inner">
                <RotateCcw :size="16" :stroke-width="1.75" />
                WATCH REPLAY
              </span>
            </BaseButton>
          </div>
        </BasePanel>

        <BasePanel v-if="match.games.length > 0" title="GAMES">
          <GameSummaryList :games="match.games" />
        </BasePanel>
      </template>

      <div v-else-if="match.status !== 'failed'" class="waiting-text">
        對局尚未完成，頁面會自動更新。
      </div>
    </template>
  </PageLayout>
</template>

<style scoped>
.state-text,
.waiting-text {
  font-family: var(--font-mono);
  font-size: 0.85rem;
  color: var(--text-secondary);
}

.overview-head {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  margin-bottom: 1.5rem;
}

.polling-tag {
  font-family: var(--font-mono);
  font-size: 0.65rem;
  letter-spacing: 0.08em;
  color: var(--text-secondary);
}

.info-grid {
  display: flex;
  flex-wrap: wrap;
  gap: 1.5rem 2rem;
}

.info-item,
.result-item {
  display: flex;
  flex-direction: column;
  gap: 0.35rem;
}

.info-label {
  font-family: var(--font-mono);
  font-size: 0.65rem;
  letter-spacing: 0.08em;
  color: var(--text-secondary);
}

.info-value,
.result-value {
  font-family: var(--font-mono);
  font-size: 0.85rem;
  color: var(--text-primary);
}

.result-value {
  font-weight: 600;
}

.players-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 0.75rem;
}

.result-summary {
  display: flex;
  flex-wrap: wrap;
  gap: 2rem;
}

.result-actions {
  margin-top: 1.75rem;
  display: flex;
  justify-content: flex-start;
}

.btn-inner {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
}
</style>
