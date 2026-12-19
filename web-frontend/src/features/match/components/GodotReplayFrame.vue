<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref } from 'vue'
import { RotateCcw } from 'lucide-vue-next'
import type { ReplayResponse } from '../api'
import BaseButton from '@/shared/components/BaseButton.vue'
import StatusBanner from '@/shared/components/StatusBanner.vue'

interface Props {
  replay: ReplayResponse
}

const props = defineProps<Props>()

const GODOT_IFRAME_SRC = '/godot/index.html'
const GODOT_SOURCE = 'abg-godot'
const WEB_SOURCE = 'abg-web'

const iframeRef = ref<HTMLIFrameElement | null>(null)
const isReady = ref(false)
const isPlaying = ref(false)
const isFinished = ref(false)
const currentGameNumber = ref<number | null>(null)
const errorMessage = ref('')

const isRecord = (value: unknown): value is Record<string, unknown> =>
  typeof value === 'object' && value !== null && !Array.isArray(value)

const gameData = computed(() => {
  return props.replay.games.map((game) => {
    const frames = game.replay_frames
    if (!Array.isArray(frames)) return null
    const candidate = frames.find(
      (frame) => isRecord(frame) && 'init' in frame && 'log' in frame
    )
    return candidate && isRecord(candidate) ? candidate : null
  })
})

const hasValidReplayData = computed(() => {
  if (gameData.value.length === 0) return false
  return gameData.value.every((game) => game !== null)
})

const postToGodot = (payload: Record<string, unknown>) => {
  iframeRef.value?.contentWindow?.postMessage(payload, window.location.origin)
}

const sendLoad = () => {
  if (!hasValidReplayData.value) return
  errorMessage.value = ''
  isFinished.value = false
  isPlaying.value = true
  currentGameNumber.value = null
  const plainGames = JSON.parse(JSON.stringify(gameData.value))
  postToGodot({ source: WEB_SOURCE, type: 'load', games: plainGames })
}

const restart = () => {
  if (!isReady.value || !hasValidReplayData.value) return
  errorMessage.value = ''
  isFinished.value = false
  isPlaying.value = true
  currentGameNumber.value = null
  postToGodot({ source: WEB_SOURCE, type: 'restart' })
}

const handleMessage = (event: MessageEvent) => {
  if (event.source !== iframeRef.value?.contentWindow) return
  const data = event.data
  if (!isRecord(data) || data.source !== GODOT_SOURCE) return

  const type = data.type
  if (type === 'ready') {
    isReady.value = true
    sendLoad()
    return
  }
  if (type === 'gameStart') {
    isPlaying.value = true
    const gameNumber = data.gameNumber
    currentGameNumber.value = typeof gameNumber === 'number' ? gameNumber : null
    return
  }
  if (type === 'gameEnd') {
    return
  }
  if (type === 'allFinished') {
    isPlaying.value = false
    isFinished.value = true
    currentGameNumber.value = null
    return
  }
  if (type === 'error') {
    isPlaying.value = false
    errorMessage.value = typeof data.message === 'string' ? data.message : '回放播放失敗'
  }
}

onMounted(() => {
  window.addEventListener('message', handleMessage)
})

onUnmounted(() => {
  window.removeEventListener('message', handleMessage)
})
</script>

<template>
  <div class="godot-replay">
    <StatusBanner v-if="errorMessage" type="error" :message="errorMessage" />

    <StatusBanner
      v-if="!hasValidReplayData && replay.games.length > 0"
      type="error"
      message="回放資料格式不符合 Godot 播放器格式"
    />

    <template v-else>
      <div class="toolbar">
        <span class="status-text">
          <template v-if="!isReady">LOADING GODOT...</template>
          <template v-else-if="isFinished">REPLAY COMPLETE</template>
          <template v-else-if="isPlaying && currentGameNumber">
            PLAYING GAME {{ currentGameNumber }} / {{ replay.games.length }}
          </template>
          <template v-else-if="isPlaying">STARTING...</template>
          <template v-else>READY</template>
        </span>

        <BaseButton variant="secondary" :disabled="!isReady" @click="restart">
          <span class="btn-inner">
            <RotateCcw :size="15" :stroke-width="1.75" />
            REPLAY ALL
          </span>
        </BaseButton>
      </div>

      <div class="iframe-frame">
        <iframe
          ref="iframeRef"
          :src="GODOT_IFRAME_SRC"
          title="Godot replay player"
        />
      </div>
    </template>
  </div>
</template>

<style scoped>
.godot-replay {
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.toolbar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 1rem;
}

.status-text {
  font-family: var(--font-mono);
  font-size: 0.75rem;
  letter-spacing: 0.08em;
  color: var(--text-secondary);
}

.btn-inner {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
}

.iframe-frame {
  width: 100%;
  aspect-ratio: 16 / 9;
  border: 1px solid var(--border-subtle);
  background-color: #000;
}

.iframe-frame iframe {
  display: block;
  width: 100%;
  height: 100%;
  border: 0;
}
</style>
