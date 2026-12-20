import { useQuery } from '@tanstack/react-query'
import { apiFetch } from '../../api/client'
import type { GameSearchResponse } from './types'

/**
 * Busca juegos por nombre a traves del backend (GET /api/v1/games/search).
 * El frontend nunca llama directamente a Steam.
 */
export function useGameSearch(term: string) {
  const trimmed = term.trim()
  return useQuery({
    queryKey: ['game-search', trimmed.toLowerCase()],
    queryFn: () =>
      apiFetch<GameSearchResponse>(`/games/search?q=${encodeURIComponent(trimmed)}`),
    enabled: trimmed.length >= 2,
    retry: false,
  })
}
