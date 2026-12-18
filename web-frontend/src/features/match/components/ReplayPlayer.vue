<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref } from 'vue'
import { Pause, Play, RotateCcw } from 'lucide-vue-next'
import type { ReplayResponse, Winner } from '../api'
import { parseReplayFrames } from '../replay'
import BaseButton from '@/shared/components/BaseButton.vue'
import ReplayBoard from './ReplayBoard.vue'

interface Props {
  replay: ReplayResponse
  autoPlay?: boolean
  speedMs?: number
}

const props = withDefaults(defineProps<Props>(), {
  autoPlay: true,
  speedMs: 500,
})

const SPEED_OPTIONS = [
  { label: '0.5x', value: 1000 },
  { label: '1x', value: 500 },
  { label: '2x', value: 250 },
]

const currentGameIndex = ref(0)
const frameIndex = ref(0)
const isPlaying = ref(false)
const speedState = ref(props.speedMs)
const hasCompletedAll = ref(false)

let timer: ReturnType<typeof setTimeout> | null = null

const parsedGames = computed(() =>
  props.replay.games.map((game) => parseReplayFrames(game.replay_frames))
)
const currentGame = computed(() => props.replay.games[currentGameIndex.value] ?? null)
const currentParsed = computed(
  () => parsedGames.value[currentGameIndex.value] ?? { format: 'empty', states: [], actionLogs: [] }
)
const totalFrames = computed(() => currentParsed.value.states.length)
const currentUnits = computed(() => currentParsed.value.states[frameIndex.value] ?? [])
const currentLog = computed(() => {
  if (frameIndex.value === 0) return []
  return currentParsed.value.actionLogs[frameIndex.value - 1] ?? []
})
const isCurrentEmpty = computed(() => totalFrames.value === 0)
const isLastGame = computed(() => currentGameIndex.value >= props.replay.games.length - 1)

const formatWinner = (winner: Winner) => {
  if (winner === 'draw') return 'DRAW'
  return winner === 'player_one' ? 'PLAYER ONE' : 'PLAYER TWO'
}

const clearTimer = () => {
  if (timer !== null) {
    clearTimeout(timer)
    timer = null
  }
}

const finishPlayback = () => {
  isPlaying.value = false
  hasCompletedAll.value = true
  clearTimer()
}

const scheduleNext = () => {
  clearTimer()
  if (!isPlaying.value) return
  timer = setTimeout(() => {
    timer = null
    advance()
  }, speedState.value)
}

const advance = () => {
  if (!isPlaying.value) return

  if (isCurrentEmpty.value || frameIndex.value >= totalFrames.value - 1) {
    if (!isLastGame.value) {
      currentGameIndex.value += 1
      frameIndex.value = 0
      if (isCurrentEmpty.value) {
        advance()
      } else {
        scheduleNext()
      }
      return
    }
    finishPlayback()
    return
  }

  frameIndex.value += 1
  scheduleNext()
}

const play = () => {
  if (props.replay.games.length === 0 || isCurrentEmpty.value) return
  if (isPlaying.value) return

  if (isLastGame.value && frameIndex.value >= totalFrames.value - 1) {
    currentGameIndex.value = 0
    frameIndex.value = 0
    hasCompletedAll.value = false
  }

  isPlaying.value = true
  scheduleNext()
}

const pause = () => {
  isPlaying.value = false
  clearTimer()
}

const togglePlay = () => {
  if (isPlaying.value) {
    pause()
  } else {
    play()
  }
}

const replayAll = () => {
  pause()
  currentGameIndex.value = 0
  frameIndex.value = 0
  hasCompletedAll.value = false
  play()
}

const selectGame = (index: number) => {
  pause()
  currentGameIndex.value = index
  frameIndex.value = 0
  hasCompletedAll.value = false
}

const selectSpeed = (value: number) => {
  speedState.value = value
  if (isPlaying.value) scheduleNext()
}

onMounted(() => {
  if (props.autoPlay) play()
})

onUnmounted(clearTimer)
</script>

<template>
  <div class="replay-player">
    <div v-if="replay.games.length === 0" class="state-text">此對局沒有回放資料</div>

    <template v-else>
      <div class="game-tabs">
        <button
          v-for="(game, index) in replay.games"
          :key="game.game_number"
          type="button"
          class="game-tab"
          :class="{ 'is-active': index === currentGameIndex }"
          @click="selectGame(index)"
        >
          GAME {{ game.game_number }}
        </button>
      </div>

      <div v-if="currentGame" class="game-result-line">
        <span>FIRST MOVER: {{ formatWinner(currentGame.first_mover) }}</span>
        <span>WINNER: {{ formatWinner(currentGame.winner) }}</span>
        <span>
          SCORE: {{ currentGame.player_one_score }} : {{ currentGame.player_two_score }}
        </span>
        <span>REASON: {{ currentGame.termination_reason }}</span>
      </div>

      <div class="controls">
        <BaseButton variant="secondary" :disabled="isCurrentEmpty" @click="togglePlay">
          <span class="btn-inner">
            <Pause v-if="isPlaying" :size="15" :stroke-width="2" />
            <Play v-else :size="15" :stroke-width="2" />
            {{ isPlaying ? 'PAUSE' : 'PLAY' }}
          </span>
        </BaseButton>

        <BaseButton variant="secondary" :disabled="isCurrentEmpty" @click="replayAll">
          <span class="btn-inner">
            <RotateCcw :size="15" :stroke-width="1.75" />
            REPLAY ALL
          </span>
        </BaseButton>

        <div class="speed-group">
          <button
            v-for="option in SPEED_OPTIONS"
            :key="option.value"
            type="button"
            class="speed-btn"
            :class="{ 'is-active': speedState === option.value }"
            @click="selectSpeed(option.value)"
          >
            {{ option.label }}
          </button>
        </div>

        <span class="frame-counter">
          FRAME {{ frameIndex }} / {{ Math.max(0, totalFrames - 1) }}
        </span>
      </div>

      <div v-if="isCurrentEmpty" class="state-text">此局沒有回放資料</div>
      <ReplayBoard v-else :units="currentUnits" />

      <div class="log-panel">
        <span class="log-title">ACTIONS</span>
        <ul v-if="currentLog.length > 0" class="log-list">
          <li v-for="(entry, index) in currentLog" :key="`${index}-${entry}`">{{ entry }}</li>
        </ul>
        <span v-else class="log-empty">
          {{ frameIndex === 0 ? 'INITIAL BOARD' : '—' }}
        </span>
      </div>

      <div class="total-result">
        <span class="result-label">TOTAL RESULT</span>
        <span class="result-value">
          {{ formatWinner(replay.winner) }} —
          {{ replay.player_one_total_score }} : {{ replay.player_two_total_score }}
        </span>
        <span v-if="hasCompletedAll" class="complete-tag">REPLAY COMPLETE</span>
      </div>
    </template>
  </div>
</template>

<style scoped>
.replay-player {
  display: flex;
  flex-direction: column;
  gap: 1.25rem;
}

.state-text {
  font-family: var(--font-mono);
  font-size: 0.85rem;
  color: var(--text-secondary);
}

.game-tabs {
  display: flex;
  gap: 0.5rem;
}

.game-tab,
.speed-btn {
  font-family: var(--font-mono);
  font-size: 0.75rem;
  letter-spacing: 0.08em;
  padding: 0.45rem 0.75rem;
  background: transparent;
  border: 1px solid var(--border-subtle);
  color: var(--text-secondary);
  cursor: pointer;
  transition: color 0.15s ease, border-color 0.15s ease;
}

.game-tab:hover,
.speed-btn:hover {
  color: var(--text-primary);
  border-color: var(--text-secondary);
}

.game-tab.is-active,
.speed-btn.is-active {
  color: var(--bg-primary);
  background-color: var(--text-primary);
  border-color: var(--text-primary);
}

.game-result-line {
  display: flex;
  flex-wrap: wrap;
  gap: 0.5rem 1.5rem;
  font-family: var(--font-mono);
  font-size: 0.7rem;
  letter-spacing: 0.05em;
  color: var(--text-secondary);
}

.controls {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 0.6rem;
}

.btn-inner {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
}

.speed-group {
  display: flex;
  gap: 0.35rem;
  margin-left: 0.4rem;
}

.frame-counter {
  margin-left: auto;
  font-family: var(--font-mono);
  font-size: 0.7rem;
  color: var(--text-secondary);
}

.log-panel {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
  padding: 1rem;
  border: 1px solid var(--border-subtle);
  background-color: var(--bg-secondary);
}

.log-title {
  font-family: var(--font-mono);
  font-size: 0.65rem;
  letter-spacing: 0.08em;
  color: var(--text-secondary);
}

.log-list {
  list-style: none;
  display: flex;
  flex-direction: column;
  gap: 0.25rem;
  font-family: var(--font-mono);
  font-size: 0.75rem;
  color: var(--text-primary);
}

.log-empty {
  font-family: var(--font-mono);
  font-size: 0.75rem;
  color: var(--text-secondary);
}

.total-result {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 0.75rem 1.25rem;
  padding: 1rem;
  border: 1px solid var(--border-subtle);
  background-color: var(--bg-secondary);
}

.result-label {
  font-family: var(--font-mono);
  font-size: 0.65rem;
  letter-spacing: 0.08em;
  color: var(--text-secondary);
}

.result-value {
  font-family: var(--font-mono);
  font-size: 0.85rem;
  font-weight: 600;
  color: var(--text-primary);
}

.complete-tag {
  margin-left: auto;
  font-family: var(--font-mono);
  font-size: 0.7rem;
  letter-spacing: 0.08em;
  color: #22c55e;
}
</style>
