<script setup lang="ts">
import { computed, ref } from 'vue'
import type { BotSummary } from '@/features/bot/api'
import type { PresetBotSummary } from '@/features/bot/presets'
import type { MatchCreateRequest } from '../api'
import BaseForm from '@/shared/components/BaseForm.vue'
import BaseSelect from '@/shared/components/BaseSelect.vue'
import BaseInput from '@/shared/components/BaseInput.vue'

interface Props {
  bots: BotSummary[]
  presetBots?: PresetBotSummary[]
  loading?: boolean
  errorMessage?: string
}

const props = withDefaults(defineProps<Props>(), {
  presetBots: () => [],
  loading: false,
  errorMessage: '',
})

const emit = defineEmits<{
  submit: [payload: MatchCreateRequest]
}>()

const INT64_MIN = -9223372036854775808n
const INT64_MAX = 9223372036854775807n

const playerOneBotId = ref('')
const playerTwoBotId = ref('')
const seed = ref('')
const validationError = ref('')

const botOptions = computed(() => [
  { value: '', label: 'SELECT A BOT', disabled: true },
  ...props.bots.map((bot) => ({
    value: String(bot.id),
    label: `${bot.name} (#${bot.id})`,
  })),
  ...props.presetBots.map((preset) => ({
    value: String(preset.id),
    label: `[預設] ${preset.name}`,
  })),
])

const handleSubmit = () => {
  if (props.loading) return
  validationError.value = ''

  if (!playerOneBotId.value) {
    validationError.value = '請選擇 PLAYER ONE 的 Bot'
    return
  }
  if (!playerTwoBotId.value) {
    validationError.value = '請選擇 PLAYER TWO 的 Bot'
    return
  }

  const trimmedSeed = seed.value.trim()
  let parsedSeed: number | undefined
  if (trimmedSeed !== '') {
    if (!/^-?\d+$/.test(trimmedSeed)) {
      validationError.value = 'Seed 必須是整數'
      return
    }
    const bigSeed = BigInt(trimmedSeed)
    if (bigSeed < INT64_MIN || bigSeed > INT64_MAX) {
      validationError.value = 'Seed 超出 int64 範圍'
      return
    }
    parsedSeed = Number(bigSeed)
  }

  emit('submit', {
    player_one_bot_id: Number(playerOneBotId.value),
    player_two_bot_id: Number(playerTwoBotId.value),
    ...(parsedSeed !== undefined ? { seed: parsedSeed } : {}),
  })
}
</script>

<template>
  <BaseForm
    submit-text="CREATE MATCH"
    loading-text="CREATING..."
    :loading="loading"
    :error-message="validationError || errorMessage"
    @submit="handleSubmit"
  >
    <BaseSelect
      id="match-player-one"
      v-model="playerOneBotId"
      label="PLAYER ONE (FIRST MOVER IN GAME 1)"
      :options="botOptions"
      :disabled="loading"
    />

    <BaseSelect
      id="match-player-two"
      v-model="playerTwoBotId"
      label="PLAYER TWO (FIRST MOVER IN GAME 2)"
      :options="botOptions"
      :disabled="loading"
    />

    <BaseInput
      id="match-seed"
      v-model="seed"
      label="SEED (OPTIONAL)"
      placeholder="Leave empty to let the platform choose"
      :disabled="loading"
    />
  </BaseForm>
</template>
