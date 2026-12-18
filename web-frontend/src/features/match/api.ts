import { http } from '@/shared/api/http'
import type { Language } from '@/features/bot/api'

export type MatchStatus = 'queued' | 'running' | 'finished' | 'failed'
export type Winner = 'player_one' | 'player_two' | 'draw'
export type FirstMover = 'player_one' | 'player_two'

export interface PlayerRef {
  bot_id: number
  bot_name: string
  user_id: number
  user_name: string
  language: Language
}

export interface MatchSummary {
  id: string
  game_type: string
  status: MatchStatus
  player_one: PlayerRef
  player_two: PlayerRef
  winner: Winner | null
  player_one_total_score: number | null
  player_two_total_score: number | null
  created_at: string
  started_at: string | null
  finished_at: string | null
}

export interface GameSummary {
  game_number: number
  first_mover: FirstMover
  winner: Winner
  player_one_score: number
  player_two_score: number
  termination_reason: string
  has_replay: boolean
  player_one_stderr: string
  player_two_stderr: string
}

export interface MatchDetail extends MatchSummary {
  seed: number
  error_message: string | null
  games: GameSummary[]
}

export interface MatchListResponse {
  items: MatchSummary[]
  total: number
}

export interface MatchCreateRequest {
  player_one_bot_id: number
  player_two_bot_id: number
  seed?: number
}

export interface MatchListParams {
  limit?: number
  offset?: number
  status?: MatchStatus
  mine?: boolean
}

export interface ReplayGame {
  game_number: number
  first_mover: FirstMover
  winner: Winner
  player_one_score: number
  player_two_score: number
  termination_reason: string
  player_one_stderr: string
  player_two_stderr: string
  replay_frames: unknown[]
}

export interface ReplayResponse {
  match_id: string
  game_type: string
  seed: number
  winner: Winner
  player_one_total_score: number
  player_two_total_score: number
  player_one: PlayerRef
  player_two: PlayerRef
  games: ReplayGame[]
}

export const matchApi = {
  list(params: MatchListParams = {}) {
    const query = new URLSearchParams()
    if (params.limit !== undefined) query.set('limit', String(params.limit))
    if (params.offset !== undefined) query.set('offset', String(params.offset))
    if (params.status !== undefined) query.set('status', params.status)
    if (params.mine !== undefined) query.set('mine', String(params.mine))
    const suffix = query.toString() ? `?${query.toString()}` : ''
    return http<MatchListResponse>(`/matches${suffix}`, { method: 'GET' })
  },
  create(payload: MatchCreateRequest) {
    return http<MatchDetail>('/matches', {
      method: 'POST',
      body: JSON.stringify(payload),
    })
  },
  get(matchId: string) {
    return http<MatchDetail>(`/matches/${matchId}`, { method: 'GET' })
  },
  getReplay(matchId: string) {
    return http<ReplayResponse>(`/matches/${matchId}/replay`, { method: 'GET' })
  },
}
