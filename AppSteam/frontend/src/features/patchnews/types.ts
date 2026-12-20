export interface PatchItem {
  gid: string
  title: string
  url: string
  publishedAt: string
  summary: string
  truncated: boolean
  automatic: boolean
}

export interface GamePatches {
  appId: number
  /** Nombre del juego solo en modo steamId; en modo appIds es null. */
  name: string | null
  patches: PatchItem[]
  /** Aviso cuando Steam fallo solo para este juego. */
  note: string | null
  /** true si Steam lo devuelve como juego prestado (biblioteca familiar). */
  familyShared: boolean
}

export interface PatchesResponse {
  attribution: string
  generatedAt: string
  days: number
  games: GamePatches[]
  /** Aviso general: orden aproximado por actividad reciente o cuenta sin actividad visible. */
  note: string | null
}

export interface GameSearchResult {
  appId: number
  name: string
  imageUrl: string | null
}

export interface GameSearchResponse {
  query: string
  results: GameSearchResult[]
}
