<script setup lang="ts">
import { ref } from 'vue'
import { Trophy } from 'lucide-vue-next'
import { challengeApi, type SharedBot } from '@/features/challenge/api'

interface Props {
  botId: number
  sharedId?: number | null
}

const props = withDefaults(defineProps<Props>(), {
  sharedId: null,
})

const emit = defineEmits<{
  published: [shared: SharedBot]
  unpublished: [botId: number]
  error: [message: string]
}>()

const isBusy = ref(false)

const handlePublish = async () => {
  if (isBusy.value) return
  isBusy.value = true
  try {
    const shared = await challengeApi.publish(props.botId)
    emit('published', shared)
  } catch (err) {
    emit('error', err instanceof Error ? err.message : '發佈失敗，請稍後再試')
  } finally {
    isBusy.value = false
  }
}

const handleUnpublish = async () => {
  if (isBusy.value || props.sharedId === null) return
  isBusy.value = true
  try {
    await challengeApi.remove(props.sharedId)
    emit('unpublished', props.botId)
  } catch (err) {
    emit('error', err instanceof Error ? err.message : '取消發佈失敗，請稍後再試')
  } finally {
    isBusy.value = false
  }
}
</script>

<template>
  <button
    v-if="sharedId !== null"
    type="button"
    class="publish-btn is-published"
    :disabled="isBusy"
    title="取消發佈"
    @click="handleUnpublish"
  >
    <Trophy :size="14" :stroke-width="1.75" />
    <span>{{ isBusy ? '...' : 'PUBLISHED' }}</span>
  </button>
  <button
    v-else
    type="button"
    class="publish-btn"
    :disabled="isBusy"
    @click="handlePublish"
  >
    <Trophy :size="14" :stroke-width="1.75" />
    <span>{{ isBusy ? '...' : 'PUBLISH' }}</span>
  </button>
</template>

<style scoped>
.publish-btn {
  display: inline-flex;
  align-items: center;
  gap: 0.35rem;
  padding: 0.4rem 0.6rem;
  font-family: var(--font-mono);
  font-size: 0.75rem;
  letter-spacing: 0.08em;
  background: transparent;
  border: 1px solid var(--border-subtle);
  color: var(--text-secondary);
  cursor: pointer;
  transition: color 0.15s ease, border-color 0.15s ease;
}

.publish-btn:hover:not(:disabled) {
  color: var(--text-primary);
  border-color: var(--text-primary);
}

.publish-btn.is-published {
  color: var(--text-primary);
  border-color: var(--text-primary);
}

.publish-btn:disabled {
  opacity: 0.4;
  cursor: not-allowed;
}
</style>
