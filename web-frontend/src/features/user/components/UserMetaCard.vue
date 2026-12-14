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
  display: flex;
  align-items: flex-start;
  gap: 2.5rem;
  margin-bottom: 2.25rem;
}

.meta-item {
  display: flex;
  flex-direction: column;
  gap: 0.4rem;
}

.meta-item + .meta-item {
  padding-left: 2.5rem;
  border-left: 1px solid var(--border-subtle);
}

.meta-label {
  font-family: var(--font-mono);
  font-size: 0.7rem;
  letter-spacing: 0.08em;
  color: var(--text-secondary);
}

.meta-value {
  font-family: var(--font-mono);
  font-size: 0.95rem;
  font-weight: 600;
  color: var(--text-primary);
}
</style>
