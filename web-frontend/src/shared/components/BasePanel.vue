<script setup lang="ts">
import type { Component } from 'vue'

interface Props {
  title: string
  icon?: Component
}

defineProps<Props>()
</script>

<template>
  <section class="panel">
    <header class="panel-header">
      <component :is="icon" v-if="icon" :size="18" :stroke-width="1.75" />
      <h2>{{ title }}</h2>
    </header>
    <slot />
  </section>
</template>

<style scoped>
.panel {
  padding: 2rem;
  border: 1px solid var(--border-subtle);
  background-color: var(--bg-secondary);
}

.panel-header {
  display: flex;
  align-items: center;
  gap: 0.6rem;
  margin-bottom: 1.5rem;
  padding-bottom: 0.85rem;
  border-bottom: 1px solid var(--border-subtle);
}

.panel-header h2 {
  font-family: var(--font-mono);
  font-size: 1rem;
  letter-spacing: 0.08em;
}
</style>
