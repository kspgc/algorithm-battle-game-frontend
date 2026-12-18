<script setup lang="ts">
import { User } from 'lucide-vue-next'
import BasePanel from '@/shared/components/BasePanel.vue'

interface Props {
  user: {
    user_name: string
    role: string
    created_at?: string
  }
}

defineProps<Props>()
</script>

<template>
  <BasePanel title="WELCOME" :icon="User">
    <p class="club-tag">KSPGC // KS PROGRAMMING CLUB</p>
    <h2 class="game-title">Algorithm Battle Game</h2>

    <div class="identity-grid">
      <div class="identity-item">
        <span class="identity-label">USER</span>
        <span class="identity-value">{{ user.user_name }}</span>
      </div>
      <div class="identity-item">
        <span class="identity-label">ROLE</span>
        <span class="identity-value">{{ user.role.toUpperCase() }}</span>
      </div>
      <div v-if="user.created_at" class="identity-item">
        <span class="identity-label">JOINED</span>
        <span class="identity-value">
          {{ new Date(user.created_at).toLocaleDateString() }}
        </span>
      </div>
    </div>
  </BasePanel>
</template>

<style scoped>
.club-tag {
  font-family: var(--font-mono);
  font-size: 0.75rem;
  letter-spacing: 0.15em;
  color: var(--text-secondary);
  margin-bottom: 0.6rem;
}

.game-title {
  font-family: var(--font-mono);
  font-size: 1.35rem;
  font-weight: 700;
  letter-spacing: -0.01em;
  color: var(--text-primary);
  margin-bottom: 2rem;
}

.identity-grid {
  display: flex;
  align-items: flex-start;
  gap: 2.5rem;
}

.identity-item {
  display: flex;
  flex-direction: column;
  gap: 0.4rem;
}

.identity-item + .identity-item {
  padding-left: 2.5rem;
  border-left: 1px solid var(--border-subtle);
}

.identity-label {
  font-family: var(--font-mono);
  font-size: 0.7rem;
  letter-spacing: 0.08em;
  color: var(--text-secondary);
}

.identity-value {
  font-family: var(--font-mono);
  font-size: 0.95rem;
  font-weight: 600;
  color: var(--text-primary);
}
</style>
