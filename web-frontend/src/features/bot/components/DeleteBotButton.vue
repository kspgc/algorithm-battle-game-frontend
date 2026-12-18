<script setup lang="ts">
import { onUnmounted, ref } from 'vue'
import { Trash2 } from 'lucide-vue-next'
import { botApi } from '../api'

interface Props {
  botId: number
}

const props = defineProps<Props>()

const emit = defineEmits<{
  deleted: [botId: number]
  error: [message: string]
}>()

const CONFIRM_ARM_DELAY_MS = 300
const isConfirming = ref(false)
const isDeleting = ref(false)
const isConfirmArmed = ref(false)
let armTimer: ReturnType<typeof setTimeout> | null = null

const clearArmTimer = () => {
  if (armTimer !== null) {
    clearTimeout(armTimer)
    armTimer = null
  }
}

const startConfirm = () => {
  isConfirming.value = true
  isConfirmArmed.value = false
  clearArmTimer()
  armTimer = setTimeout(() => {
    isConfirmArmed.value = true
    armTimer = null
  }, CONFIRM_ARM_DELAY_MS)
}

const cancelConfirm = () => {
  clearArmTimer()
  isConfirming.value = false
  isConfirmArmed.value = false
}

const handleConfirm = async () => {
  if (isDeleting.value || !isConfirmArmed.value) return
  isDeleting.value = true
  try {
    await botApi.remove(props.botId)
    cancelConfirm()
    emit('deleted', props.botId)
  } catch (err) {
    emit('error', err instanceof Error ? err.message : '刪除失敗，請稍後再試')
  } finally {
    isDeleting.value = false
  }
}

onUnmounted(clearArmTimer)
</script>

<template>
  <div class="delete-action">
    <template v-if="isConfirming">
      <button
        type="button"
        class="confirm-btn"
        :disabled="isDeleting || !isConfirmArmed"
        @click="handleConfirm"
      >
        {{ isDeleting ? '...' : 'YES' }}
      </button>
      <button
        type="button"
        class="cancel-btn"
        :disabled="isDeleting"
        @click="cancelConfirm"
      >
        NO
      </button>
      <span class="confirm-text">DELETE?</span>
    </template>
    <button v-else type="button" class="delete-btn" @click="startConfirm">
      <Trash2 :size="14" :stroke-width="1.75" />
      <span>DELETE</span>
    </button>
  </div>
</template>

<style scoped>
.delete-action {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
  font-family: var(--font-mono);
  font-size: 0.75rem;
  letter-spacing: 0.08em;
}

.delete-btn {
  display: inline-flex;
  align-items: center;
  gap: 0.35rem;
  padding: 0.4rem 0.6rem;
  background: transparent;
  border: 1px solid var(--border-subtle);
  color: var(--text-secondary);
  cursor: pointer;
  transition: color 0.15s ease, border-color 0.15s ease;
}

.delete-btn:hover {
  color: #ef4444;
  border-color: #ef4444;
}

.confirm-text {
  color: var(--text-secondary);
}

.confirm-btn,
.cancel-btn {
  padding: 0.4rem 0.6rem;
  border: 1px solid var(--border-subtle);
  background: transparent;
  color: var(--text-primary);
  cursor: pointer;
}

.confirm-btn:hover:not(:disabled) {
  border-color: #ef4444;
  color: #ef4444;
}

.cancel-btn:hover:not(:disabled) {
  border-color: var(--text-primary);
}

.confirm-btn:disabled,
.cancel-btn:disabled {
  opacity: 0.4;
  cursor: not-allowed;
}
</style>
