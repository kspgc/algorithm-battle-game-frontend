<script setup lang="ts">
import { computed } from 'vue'
import type { BoardUnit } from '../replay'

const props = defineProps<{
  units: BoardUnit[]
}>()

const width = computed(() => Math.max(1, ...props.units.map((unit) => unit.x + 1)))
const height = computed(() => Math.max(1, ...props.units.map((unit) => unit.y + 1)))

const cells = computed(() => {
  const result: { x: number; y: number; units: BoardUnit[] }[] = []
  for (let y = height.value - 1; y >= 0; y--) {
    for (let x = 0; x < width.value; x++) {
      result.push({
        x,
        y,
        units: props.units.filter((unit) => unit.x === x && unit.y === y),
      })
    }
  }
  return result
})
</script>

<template>
  <div class="board-wrapper">
    <div
      class="board"
      :style="{
        gridTemplateColumns: `repeat(${width}, minmax(52px, 1fr))`,
        gridTemplateRows: `repeat(${height}, minmax(52px, auto))`,
      }"
    >
      <div v-for="cell in cells" :key="`${cell.x}-${cell.y}`" class="cell">
        <div
          v-for="unit in cell.units"
          :key="unit.id"
          class="unit"
          :class="[
            unit.owner === 'player_one' ? 'owner-one' : 'owner-two',
            { 'is-dead': !unit.alive },
          ]"
        >
          <span class="unit-type">{{ unit.unitType }}</span>
          <span class="unit-id">{{ unit.id }}</span>
          <span class="unit-hp">{{ unit.hp }}/{{ unit.maxHp }}</span>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.board-wrapper {
  overflow-x: auto;
  padding: 0.75rem;
  border: 1px solid var(--border-subtle);
  background-color: var(--bg-primary);
}

.board {
  display: grid;
  gap: 1px;
  min-width: min-content;
  background-color: var(--border-subtle);
}

.cell {
  display: flex;
  flex-direction: column;
  justify-content: center;
  gap: 0.25rem;
  min-height: 52px;
  padding: 0.25rem;
  background-color: var(--bg-secondary);
}

.unit {
  display: flex;
  flex-direction: column;
  gap: 0.1rem;
  padding: 0.3rem;
  border: 1px solid currentColor;
  font-family: var(--font-mono);
  font-size: 0.6rem;
  line-height: 1.25;
}

.owner-one {
  color: #60a5fa;
}

.owner-two {
  color: #f87171;
}

.unit.is-dead {
  opacity: 0.35;
  text-decoration: line-through;
}

.unit-type {
  font-weight: 600;
}

.unit-id {
  color: var(--text-secondary);
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.unit-hp {
  color: var(--text-primary);
}
</style>
