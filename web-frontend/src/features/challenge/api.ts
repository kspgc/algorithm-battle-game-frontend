import { http } from '@/shared/api/http'
import type { Language } from '@/features/bot/api'
import type { MatchDetail } from '@/features/match/api'

export type SharedBotSort = 'latest' | 'popular'

export interface SharedBot {
  id: number
  bot_id: number
  user_id: number
  bot_name: string
  language: Language
  owner_name: string
  battle_count: number
  created_at: string
  updated_at: string
}

export interface SharedBotListResponse {
  items: SharedBot[]
  total: number
}

export interface SharedBotListParams {
  limit?: number
  offset?: number
  language?: Language
  sort?: SharedBotSort
  mine?: boolean
}

export interface SharedBotChallengeRequest {
  player_one_bot_id: number
  seed?: number
}

export const challengeApi = {
  list(params: SharedBotListParams = {}) {
    const query = new URLSearchParams()
    if (params.limit !== undefined) query.set('limit', String(params.limit))
    if (params.offset !== undefined) query.set('offset', String(params.offset))
    if (params.language !== undefined) query.set('language', params.language)
    if (params.sort !== undefined) query.set('sort', params.sort)
    if (params.mine !== undefined) query.set('mine', String(params.mine))
    const suffix = query.toString() ? `?${query.toString()}` : ''
    return http<SharedBotListResponse>(`/shared-bots${suffix}`, { method: 'GET' })
  },
  publish(botId: number) {
    return http<SharedBot>('/shared-bots', {
      method: 'POST',
      body: JSON.stringify({ bot_id: botId }),
    })
  },
  remove(sharedBotId: number) {
    return http<{ detail: string }>(`/shared-bots/${sharedBotId}`, {
      method: 'DELETE',
    })
  },
  challenge(sharedBotId: number, payload: SharedBotChallengeRequest) {
    return http<MatchDetail>(`/shared-bots/${sharedBotId}/matches`, {
      method: 'POST',
      body: JSON.stringify(payload),
    })
  },
}
