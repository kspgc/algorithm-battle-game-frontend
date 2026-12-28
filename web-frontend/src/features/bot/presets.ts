import type { Language } from './api'

export interface PresetBotSummary {
  id: number
  name: string
  language: Language
}

// TODO: 由同學填充預設 Bot 清單。
// 注意：目前後端尚未實作對應的 preset Bot 解析與使用權限，
// id 需與後端可辨識的預設 Bot 對應後才能實際建立對局。
export const PRESET_BOTS: PresetBotSummary[] = []
