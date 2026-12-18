const BASE_URL = '/api/v1'

export class ApiError extends Error {
  constructor(
    public status: number,
    message: string
  ) {
    super(message)
  }
}

function extractMessage(status: number, detail: unknown): string {
  if (typeof detail === 'string' && detail) return detail
  if (Array.isArray(detail) && detail.length > 0) {
    const first = detail[0]
    if (typeof first === 'object' && first !== null && 'msg' in first) {
      const msg = (first as { msg: unknown }).msg
      if (typeof msg === 'string' && msg) return msg
    }
  }
  return `請求失敗 (${status})`
}

export async function http<T>(endpoint: string, options: RequestInit = {}): Promise<T> {
  const token = localStorage.getItem('access_token')
  const headers = new Headers(options.headers)

  if (!headers.has('Content-Type') && !(options.body instanceof FormData)) {
    headers.set('Content-Type', 'application/json')
  }
  if (token) {
    headers.set('Authorization', `Bearer ${token}`)
  }

  const response = await fetch(`${BASE_URL}${endpoint}`, {
    ...options,
    headers,
    credentials: 'include', // 同時支援後端寫入的 HttpOnly Cookie
  })

  if (!response.ok) {
    if (response.status === 401 && endpoint !== '/user/login') {
      localStorage.removeItem('access_token')
      localStorage.removeItem('user')
      window.dispatchEvent(new CustomEvent('auth:unauthorized'))
    }

    const errorData = await response.json().catch(() => ({}))
    throw new ApiError(response.status, extractMessage(response.status, errorData.detail))
  }

  if (response.status === 204) return undefined as T
  return response.json()
}
