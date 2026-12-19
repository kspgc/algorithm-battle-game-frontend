<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ApiError } from '@/shared/api/http'
import { matchApi, type ReplayResponse, type Winner } from '../api'
import PageLayout from '@/shared/layouts/PageLayout.vue'
import BasePanel from '@/shared/components/BasePanel.vue'
import BaseButton from '@/shared/components/BaseButton.vue'
import StatusBanner from '@/shared/components/StatusBanner.vue'
import PlayerCard from '../components/PlayerCard.vue'
import GodotReplayFrame from '../components/GodotReplayFrame.vue'

const route = useRoute()
const router = useRouter()

const matchId = String(route.params.id)
const replay = ref<ReplayResponse | null>(null)
const isLoading = ref(true)
const errorMessage = ref('')
const isNotFinished = ref(false)

const formatWinner = (winner: Winner) => {
  if (winner === 'draw') return 'DRAW'
  return winner === 'player_one' ? 'PLAYER ONE' : 'PLAYER TWO'
}

const loadReplay = async () => {
  try {
    replay.value = await matchApi.getReplay(matchId)
  } catch (err) {
    if (err instanceof ApiError && err.status === 409) {
      isNotFinished.value = true
      errorMessage.value = '對局尚未完成，無法播放回放'
      return
    }
    errorMessage.value = err instanceof Error ? err.message : '載入回放失敗，請稍後再試'
  } finally {
    isLoading.value = false
  }
}

const goDetail = () => {
  router.push(`/matches/${matchId}`)
}

onMounted(loadReplay)
</script>

<template>
  <PageLayout title="REPLAY" :back-to="`/matches/${matchId}`" back-text="BACK TO MATCH" max-width="820px">
    <div v-if="isLoading" class="state-text">LOADING...</div>

    <template v-else-if="replay">
      <BasePanel title="MATCH SUMMARY">
        <div class="summary-head">
          <span class="summary-item">
            <span class="summary-label">WINNER</span>
            <span class="summary-value">{{ formatWinner(replay.winner) }}</span>
          </span>
          <span class="summary-item">
            <span class="summary-label">TOTAL SCORE</span>
            <span class="summary-value">
              {{ replay.player_one_total_score }} : {{ replay.player_two_total_score }}
            </span>
          </span>
          <span class="summary-item">
            <span class="summary-label">SEED</span>
            <span class="summary-value">{{ replay.seed }}</span>
          </span>
        </div>

        <div class="players-grid">
          <PlayerCard :player="replay.player_one" label="PLAYER ONE" />
          <PlayerCard :player="replay.player_two" label="PLAYER TWO" />
        </div>
      </BasePanel>

      <BasePanel title="REPLAY PLAYER">
        <GodotReplayFrame :replay="replay" />
      </BasePanel>
    </template>

    <template v-else>
      <StatusBanner type="error" :message="errorMessage" />
      <div class="error-actions">
        <BaseButton variant="secondary" @click="goDetail">
          {{ isNotFinished ? 'BACK TO MATCH' : 'BACK TO MATCHES' }}
        </BaseButton>
      </div>
    </template>
  </PageLayout>
</template>

<style scoped>
.state-text {
  font-family: var(--font-mono);
  font-size: 0.85rem;
  color: var(--text-secondary);
}

.summary-head {
  display: flex;
  flex-wrap: wrap;
  gap: 1.5rem 2rem;
  margin-bottom: 1.5rem;
}

.summary-item {
  display: flex;
  flex-direction: column;
  gap: 0.35rem;
}

.summary-label {
  font-family: var(--font-mono);
  font-size: 0.65rem;
  letter-spacing: 0.08em;
  color: var(--text-secondary);
}

.summary-value {
  font-family: var(--font-mono);
  font-size: 0.85rem;
  font-weight: 600;
  color: var(--text-primary);
}

.players-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 0.75rem;
}

.error-actions {
  display: flex;
  justify-content: flex-start;
}
</style>
