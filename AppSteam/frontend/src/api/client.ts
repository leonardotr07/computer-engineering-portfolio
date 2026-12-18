/**
 * Cliente HTTP unico del frontend.
 *
 * - En desarrollo: API_BASE_URL vacio -> las peticiones van a /api/v1/...
 *   del mismo origen y Vite las reenvia a http://localhost:8080 (proxy).
 * - En produccion: VITE_API_BASE_URL apunta al backend en Render y el
 *   backend permite ese origen via CORS_ALLOWED_ORIGINS.
 *
 * El frontend NUNCA llama a la Steam Web API ni conoce STEAM_API_KEY
 * (ver CONTEXTO.md §8.3).
 */

const API_BASE_URL = (import.meta.env.VITE_API_BASE_URL ?? '').replace(/\/+$/, '')
const API_PREFIX = '/api/v1'

export class ApiError extends Error {
  readonly status: number

  constructor(status: number, message: string) {
    super(message)
    this.name = 'ApiError'
    this.status = status
  }
}

export async function apiFetch<T>(path: string, init?: RequestInit): Promise<T> {
  const normalizedPath = path.startsWith('/') ? path : `/${path}`
  const url = `${API_BASE_URL}${API_PREFIX}${normalizedPath}`

  let response: Response
  try {
    response = await fetch(url, {
      ...init,
      headers: {
        Accept: 'application/json',
        ...init?.headers,
      },
    })
  } catch {
    throw new ApiError(0, 'No se ha podido conectar con el backend')
  }

  if (!response.ok) {
    let message = `Error ${response.status}`
    try {
      const body: unknown = await response.json()
      if (
        typeof body === 'object' &&
        body !== null &&
        'message' in body &&
        typeof body.message === 'string'
      ) {
        message = body.message
      }
    } catch {
      // Respuesta sin JSON: se mantiene el mensaje generico.
    }
    throw new ApiError(response.status, message)
  }

  return (await response.json()) as T
}
