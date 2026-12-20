import { useQuery } from '@tanstack/react-query'
import { apiFetch } from '../../api/client'
import type { PatchesResponse } from './types'

export type PatchMode = 'appIds' | 'steamId'

export interface PatchSearch {
  mode: PatchMode
  /** Lista normalizada "730,570" o SteamID64 de 17 digitos. */
  value: string
  days: number
}

/**
 * Consulta GET /api/v1/patches (idea 17).
 * Solo se ejecuta cuando hay una busqueda enviada (enabled).
 */
export function usePatches(search: PatchSearch | null) {
  return useQuery({
    queryKey: ['patches', search?.mode, search?.value, search?.days],
    queryFn: () => {
      if (!search) {
        throw new Error('No hay busqueda activa')
      }
      const params = new URLSearchParams({
        [search.mode]: search.value,
        days: String(search.days),
      })
      return apiFetch<PatchesResponse>(`/patches?${params.toString()}`)
    },
    enabled: search !== null,
    retry: false,
  })
}
