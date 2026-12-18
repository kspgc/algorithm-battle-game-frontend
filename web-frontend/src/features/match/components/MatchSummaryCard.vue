<script setup lang="ts">
import { computed } from 'vue'
import { useRouter } from 'vue-router'
import { RotateCcw } from 'lucide-vue-next'
import type { MatchSummary } from '../api'
import MatchStatusBadge from './MatchStatusBadge.vue'

const props = defineProps<{
  match: MatchSummary
}>()

const router = useRouter()

const isFinished = computed(() => props.match.status === 'finished')
const hasScore = computed(
  () =>
    props.match.player_one_total_score !== null && props.match.player_two_total_score !== null
)

const goDetail = () => {
  router.push(`/matches/${props.match.id}`)
}
</script>

<template>
  <article
    class="match-card"
    role="link"
    tabindex="0"
    @click="goDetail"
    @keydown.enter="goDetail"
  >
    <div class="card-top">
      <MatchStatusBadge :status="match.status" />
      <span class="created-at">{{ new Date(match.created_at).toLocaleString() }}</span>
    </div>

    <div class="matchup">
      <div class="player player-one">
        <span class="bot-name">{{ match.player_one.bot_name }}</span>
        <span class="user-name">{{ match.player_one.user_name }}</span>
      </div>

      <div class="score-box">
        <span class="score">
          {{ hasScore ? `${match.player_one_total_score} : ${match.player_two_total_score}` : '— : —' }}
        </span>
        <span v-if="match.winner" class="winner-tag">
          {{ match.winner === 'draw' ? 'DRAW' : match.winner === 'player_one' ? 'P1 WINS' : 'P2 WINS' }}
        </span>
      </div>

      <div class="player player-two">
        <span class="bot-name">{{ match.player_two.bot_name }}</span>
        <span class="user-name">{{ match.player_two.user_name }}</span>
      </div>
    </div>

    <div class="card-bottom">
      <span class="game-type">{{ match.game_type.toUpperCase() }}</span>
      <RouterLink
        v-if="isFinished"
        :to="`/matches/${match.id}/replay`"
        class="replay-link"
        @click.stop
      >
        <RotateCcw :size="13" :stroke-width="1.75" />
        REPLAY
      </RouterLink>
    </div>
  </article>
</template>

<style scoped>
.match-card {
  display: flex;
  flex-direction: column;
  gap: 1rem;
  padding: 1.5rem;
  border: 1px solid var(--border-subtle);
  background-color: var(--bg-secondary);
  cursor: pointer;
  transition: border-color 0.15s ease;
}

.match-card:hover,
.match-card:focus-visible {
  border-color: var(--text-primary);
  outline: none;
}

.card-top {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 1rem;
}

.created-at {
  font-family: var(--font-mono);
  font-size: 0.7rem;
  color: var(--text-secondary);
}

.matchup {
  display: grid;
  grid-template-columns: 1fr auto 1fr;
  align-items: center;
  gap: 1rem;
}

.player {
  display: flex;
  flex-direction: column;
  gap: 0.3rem;
  min-width: 0;
}

.player-two {
  text-align: right;
}

.bot-name {
  font-family: var(--font-mono);
  font-size: 0.95rem;
  font-weight: 600;
  color: var(--text-primary);
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.user-name {
  font-family: var(--font-mono);
  font-size: 0.7rem;
  color: var(--text-secondary);
}

.score-box {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 0.3rem;
}

.score {
  font-family: var(--font-mono);
  font-size: 1.1rem;
  font-weight: 700;
  color: var(--text-primary);
}

.winner-tag {
  font-family: var(--font-mono);
  font-size: 0.65rem;
  letter-spacing: 0.08em;
  color: var(--text-secondary);
}

.card-bottom {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 1rem;
}

.game-type {
  font-family: var(--font-mono);
  font-size: 0.65rem;
  letter-spacing: 0.08em;
  color: var(--text-secondary);
}

.replay-link {
  display: inline-flex;
  align-items: center;
  gap: 0.35rem;
  font-family: var(--font-mono);
  font-size: 0.7rem;
  letter-spacing: 0.08em;
  padding: 0.35rem 0.6rem;
  border: 1px solid var(--border-subtle);
  color: var(--text-primary);
  text-decoration: none;
  transition: border-color 0.15s ease;
}

.replay-link:hover {
  border-color: var(--text-primary);
}

@media (max-width: 520px) {
  .matchup {
    grid-template-columns: 1fr;
    text-align: center;
  }

  .player-two {
    text-align: center;
  }
}
</style>
