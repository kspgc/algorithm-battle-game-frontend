import { http } from '@/shared/api/http'

export type Language = 'python' | 'cpp' | 'javascript' | 'typescript'

export interface BotSummary {
  id: number
  name: string
  language: Language
  created_at: string
  updated_at: string
}

export interface BotResponse extends BotSummary {
  source_code: string
}

export interface BotListResponse {
  items: BotSummary[]
  total: number
}

export interface PresetBotSummary {
  id: number
  name: string
  language: Language
}

export interface PresetBotListResponse {
  items: PresetBotSummary[]
}

export interface BotCreateRequest {
  name: string
  language: Language
  source_code: string
}

export type BotUpdateRequest = Partial<BotCreateRequest>

export interface BotListParams {
  limit?: number
  offset?: number
}

export const botApi = {
  list(params: BotListParams = {}) {
    const query = new URLSearchParams()
    if (params.limit !== undefined) query.set('limit', String(params.limit))
    if (params.offset !== undefined) query.set('offset', String(params.offset))
    const suffix = query.toString() ? `?${query.toString()}` : ''
    return http<BotListResponse>(`/bots${suffix}`, { method: 'GET' })
  },
  listPresets() {
    return http<PresetBotListResponse>('/bots/presets', { method: 'GET' })
  },
  create(payload: BotCreateRequest) {
    return http<BotResponse>('/bots', {
      method: 'POST',
      body: JSON.stringify(payload),
    })
  },
  get(botId: number) {
    return http<BotResponse>(`/bots/${botId}`, { method: 'GET' })
  },
  update(botId: number, payload: BotUpdateRequest) {
    return http<BotResponse>(`/bots/${botId}`, {
      method: 'PATCH',
      body: JSON.stringify(payload),
    })
  },
  remove(botId: number) {
    return http<{ detail: string }>(`/bots/${botId}`, { method: 'DELETE' })
  },
}
