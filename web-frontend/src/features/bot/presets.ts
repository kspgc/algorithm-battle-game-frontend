import type { Language } from './api'

export interface PresetBotSummary {
  id: number
  name: string
  language: Language
}

// 與後端 battle-platform-service/app/core/preset_bots.py 的虛擬 ID 對應
export const PRESET_BOTS: PresetBotSummary[] = [
  { id: -1, name: 'Easy', language: 'python' },
  { id: -2, name: 'Normal', language: 'python' },
  { id: -3, name: 'Hard', language: 'python' },
]
