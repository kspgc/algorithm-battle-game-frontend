import { onUnmounted, ref } from 'vue'
import { ApiError } from '@/shared/api/http'
import { matchApi, type MatchDetail } from '../api'

const TERMINAL_STATUSES = ['finished', 'failed']
const MAX_CONSECUTIVE_FAILURES = 5

export function useMatchPolling(matchId: string, intervalMs = 1500) {
  const match = ref<MatchDetail | null>(null)
  const error = ref('')
  const isPolling = ref(false)

  let timer: ReturnType<typeof setTimeout> | null = null
  let stopped = true
  let consecutiveFailures = 0

  const clearTimer = () => {
    if (timer !== null) {
      clearTimeout(timer)
      timer = null
    }
  }

  const stop = () => {
    stopped = true
    isPolling.value = false
    clearTimer()
  }

  const schedule = () => {
    if (stopped) return
    isPolling.value = true
    clearTimer()
    timer = setTimeout(() => {
      timer = null
      void poll()
    }, intervalMs)
  }

  const poll = async () => {
    if (stopped) return
    try {
      const result = await matchApi.get(matchId)
      if (stopped) return
      match.value = result
      error.value = ''
      consecutiveFailures = 0
      if (TERMINAL_STATUSES.includes(result.status)) {
        stop()
        return
      }
    } catch (err) {
      if (stopped) return
      error.value = err instanceof Error ? err.message : '載入對局失敗，請稍後再試'
      if (err instanceof ApiError && err.status === 404) {
        stop()
        return
      }
      consecutiveFailures += 1
      if (consecutiveFailures >= MAX_CONSECUTIVE_FAILURES) {
        error.value = `${error.value}（連續失敗 ${MAX_CONSECUTIVE_FAILURES} 次，已停止輪詢）`
        stop()
        return
      }
    }
    schedule()
  }

  const start = () => {
    if (!stopped) return
    stopped = false
    consecutiveFailures = 0
    void poll()
  }

  onUnmounted(stop)

  return {
    match,
    error,
    isPolling,
    start,
    stop,
  }
}
