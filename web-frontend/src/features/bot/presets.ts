import easySource from './presets/easy_bot.py?raw'
import normalSource from './presets/normal_bot.py?raw'
import hardSource from './presets/hard_bot.py?raw'
import type { Language } from './api'

export interface PresetBotSummary {
  id: number
  name: string
  language: Language
}

export interface PresetBotDefinition extends PresetBotSummary {
  source_code: string
}

export const PRESET_BOTS: PresetBotDefinition[] = [
  { id: -1, name: 'Easy', language: 'python', source_code: easySource },
  { id: -2, name: 'Normal', language: 'python', source_code: normalSource },
  { id: -3, name: 'Hard', language: 'python', source_code: hardSource },
]

export function getPresetBot(botId: number): PresetBotDefinition | undefined {
  return PRESET_BOTS.find((preset) => preset.id === botId)
}

export function presetBotName(preset: PresetBotSummary): string {
  return `[預設] ${preset.name}`
}
