<script setup lang="ts">
import type { GameSummary, Winner } from '../api'

defineProps<{
  games: GameSummary[]
}>()

const formatWinner = (winner: Winner) => {
  if (winner === 'draw') return 'DRAW'
  return winner === 'player_one' ? 'PLAYER ONE' : 'PLAYER TWO'
}
</script>

<template>
  <div class="game-list">
    <article v-for="game in games" :key="game.game_number" class="game-card">
      <header class="game-header">
        <span class="game-title">GAME {{ game.game_number }}</span>
        <span class="game-result">{{ formatWinner(game.winner) }}</span>
      </header>

      <div class="game-meta">
        <div class="meta-item">
          <span class="meta-label">FIRST MOVER</span>
          <span class="meta-value">{{ formatWinner(game.first_mover) }}</span>
        </div>
        <div class="meta-item">
          <span class="meta-label">SCORE</span>
          <span class="meta-value">
            {{ game.player_one_score }} : {{ game.player_two_score }}
          </span>
        </div>
        <div class="meta-item">
          <span class="meta-label">TERMINATION</span>
          <span class="meta-value">{{ game.termination_reason }}</span>
        </div>
      </div>

      <details v-if="game.player_one_stderr" class="stderr-block">
        <summary>PLAYER ONE STDERR</summary>
        <pre>{{ game.player_one_stderr }}</pre>
      </details>

      <details v-if="game.player_two_stderr" class="stderr-block">
        <summary>PLAYER TWO STDERR</summary>
        <pre>{{ game.player_two_stderr }}</pre>
      </details>
    </article>
  </div>
</template>

<style scoped>
.game-list {
  display: flex;
  flex-direction: column;
  gap: 0.75rem;
}

.game-card {
  padding: 1.25rem;
  border: 1px solid var(--border-subtle);
  background-color: var(--bg-secondary);
}

.game-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 1rem;
  margin-bottom: 1rem;
}

.game-title {
  font-family: var(--font-mono);
  font-size: 0.85rem;
  font-weight: 600;
  letter-spacing: 0.08em;
  color: var(--text-primary);
}

.game-result {
  font-family: var(--font-mono);
  font-size: 0.75rem;
  letter-spacing: 0.08em;
  color: var(--text-primary);
}

.game-meta {
  display: flex;
  flex-wrap: wrap;
  gap: 1.5rem;
}

.meta-item {
  display: flex;
  flex-direction: column;
  gap: 0.3rem;
}

.meta-label {
  font-family: var(--font-mono);
  font-size: 0.65rem;
  letter-spacing: 0.08em;
  color: var(--text-secondary);
}

.meta-value {
  font-family: var(--font-mono);
  font-size: 0.8rem;
  color: var(--text-primary);
}

.stderr-block {
  margin-top: 1rem;
  font-family: var(--font-mono);
  font-size: 0.75rem;
  color: var(--text-secondary);
}

.stderr-block summary {
  cursor: pointer;
  letter-spacing: 0.08em;
}

.stderr-block pre {
  margin-top: 0.5rem;
  padding: 0.75rem;
  background-color: var(--bg-primary);
  border: 1px solid var(--border-subtle);
  color: var(--text-primary);
  white-space: pre-wrap;
  word-break: break-word;
  max-height: 240px;
  overflow-y: auto;
}
</style>
