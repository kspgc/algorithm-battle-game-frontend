<script setup lang="ts">
import { ArrowLeft } from 'lucide-vue-next'

interface Props {
  title: string
  backTo?: string | null
  backText?: string
  maxWidth?: string
}

withDefaults(defineProps<Props>(), {
  backTo: '/lobby',
  backText: 'BACK TO LOBBY',
  maxWidth: '680px',
})
</script>

<template>
  <main class="page-wrapper">
    <div class="page-container" :style="{ maxWidth }">
      <header class="top-bar" :class="{ 'no-back': backTo === null }">
        <RouterLink v-if="backTo !== null" :to="backTo" class="nav-back">
          <ArrowLeft :size="16" :stroke-width="2" />
          <span>{{ backText }}</span>
        </RouterLink>

        <div class="top-actions">
          <slot name="actions" />
        </div>
      </header>

      <h1 class="page-title">{{ title }}</h1>

      <div class="page-content">
        <slot />
      </div>
    </div>
  </main>
</template>

<style scoped>
.page-wrapper {
  min-height: 100vh;
  padding: 2.5rem 1.5rem 4rem;
}

.page-container {
  width: 100%;
  margin: 0 auto;
}

.top-bar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 2rem;
}

.top-bar.no-back {
  justify-content: flex-end;
}

.nav-back {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
  font-family: var(--font-mono);
  font-size: 0.85rem;
  color: var(--text-secondary);
  text-decoration: none;
}

.nav-back:hover {
  color: var(--text-primary);
}

.page-title {
  font-family: var(--font-mono);
  font-size: 1.5rem;
  letter-spacing: 0.1em;
  margin-bottom: 1.75rem;
}

.page-content {
  display: flex;
  flex-direction: column;
  gap: 1.75rem;
}
</style>
