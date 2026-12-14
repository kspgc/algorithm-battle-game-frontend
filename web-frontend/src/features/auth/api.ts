import { http } from '@/shared/api/http'

export type UserRole = 'user' | 'operator' | 'admin'

export interface UserResponse {
  id: number
  user_name: string
  role: UserRole
  created_at: string
  updated_at: string
}

export interface TokenResponse {
  access_token: string
  token_type: string
  user: UserResponse
}

export interface AuthPayload {
  user_name: string
  password: string
}

export const authApi = {
  register(payload: AuthPayload) {
    return http<UserResponse>('/user/register', {
      method: 'POST',
      body: JSON.stringify(payload),
    })
  },
  login(payload: AuthPayload) {
    return http<TokenResponse>('/user/login', {
      method: 'POST',
      body: JSON.stringify(payload),
    })
  },
  logout() {
    return http<{ detail: string }>('/user/logout', {
      method: 'POST',
    })
  },
  getMe() {
    return http<UserResponse>('/user/me', {
      method: 'GET',
    })
  },
  updateUsername(new_username: string) {
    return http<UserResponse>('/user/me/username', {
      method: 'PATCH',
      body: JSON.stringify({ new_username }),
    })
  },
  updatePassword(old_password: string, new_password: string) {
    return http<UserResponse>('/user/me/password', {
      method: 'PATCH',
      body: JSON.stringify({ old_password, new_password }),
    })
  },
  promoteUser(target_user_id: number) {
    return http<UserResponse>(`/user/${target_user_id}/promote`, {
      method: 'PATCH',
    })
  },
}
