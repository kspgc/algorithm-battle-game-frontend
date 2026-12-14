<script setup lang="ts">
import type { UserResponse } from '@/features/auth/api'

defineProps<{
  user: UserResponse
}>()
</script>

<template>
  <div class="meta-grid">
    <div class="meta-item">
      <span class="meta-label">USER ID</span>
      <span class="meta-value">#{{ user.id }}</span>
    </div>
    <div class="meta-item">
      <span class="meta-label">ROLE</span>
      <span class="meta-value">{{ user.role.toUpperCase() }}</span>
    </div>
    <div class="meta-item">
      <span class="meta-label">JOINED</span>
      <span class="meta-value">
        {{ new Date(user.created_at).toLocaleDateString() }}
      </span>
    </div>
  </div>
</template>

<style scoped>
.meta-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 1rem;
  margin-bottom: 1.75rem;
  padding: 1rem;
  background-color: var(--bg-primary);
  border: 1px solid var(--border-subtle);
}

.meta-item {
  display: flex;
  flex-direction: column;
  gap: 0.35rem;
}

.meta-label {
  font-family: var(--font-mono);
  font-size: 0.7rem;
  color: var(--text-secondary);
}

.meta-value {
  font-family: var(--font-mono);
  font-size: 0.95rem;
  font-weight: 600;
}
</style>
