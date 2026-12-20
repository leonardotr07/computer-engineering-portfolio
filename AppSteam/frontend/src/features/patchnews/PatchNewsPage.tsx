import { useState } from 'react'
import type { FormEvent, KeyboardEvent } from 'react'
import { ApiError } from '../../api/client'
import { PatchCard } from './PatchCard'
import type { PatchSearch } from './usePatches'
import { usePatches } from './usePatches'
import { useDebouncedValue } from './useDebouncedValue'
import { useGameSearch } from './useGameSearch'

const DAY_OPTIONS = [7, 30, 90] as const
const MAX_SELECTED_GAMES = 20

type UiMode = 'name' | 'steamId'

const MODE_LABELS: Record<UiMode, string> = {
  name: 'Por nombre',
  steamId: 'Steam ID',
}

interface SelectedGame {
  appId: number
  name: string | null
}

const dateTimeFormatter = new Intl.DateTimeFormat('es-ES', {
  dateStyle: 'medium',
  timeStyle: 'short',
})

export function PatchNewsPage() {
  const [mode, setMode] = useState<UiMode>('name')
  const [nameQuery, setNameQuery] = useState('')
  const [selectedGames, setSelectedGames] = useState<SelectedGame[]>([])
  const [steamIdInput, setSteamIdInput] = useState('')
  const [days, setDays] = useState<number>(30)
  const [formError, setFormError] = useState<string | null>(null)
  const [search, setSearch] = useState<PatchSearch | null>(null)
  const [analyzedNames, setAnalyzedNames] = useState<Record<number, string>>({})

  const trimmedNameQuery = nameQuery.trim()
  const debouncedQuery = useDebouncedValue(trimmedNameQuery, 300)
  const gameSearch = useGameSearch(debouncedQuery)

  const directAppId = /^\d{1,15}$/.test(trimmedNameQuery) ? Number(trimmedNameQuery) : null
  const searchActive = debouncedQuery.length >= 2
  const searching =
    searchActive && (gameSearch.isFetching || trimmedNameQuery !== debouncedQuery)
  const suggestions = searchActive ? (gameSearch.data?.results ?? []) : []
  const showDropdown =
    mode === 'name' && trimmedNameQuery.length > 0 && (directAppId !== null || searchActive)

  const query = usePatches(search)
  const { data, error, isPending, isFetching } = query
  const showPending = search !== null && isPending

  function resetResults() {
    setSearch(null)
    setAnalyzedNames({})
  }

  function handleModeChange(nextMode: UiMode) {
    if (nextMode === mode) {
      return
    }
    setMode(nextMode)
    setNameQuery('')
    setSelectedGames([])
    setSteamIdInput('')
    setFormError(null)
    resetResults()
  }

  function addGame(game: SelectedGame) {
    setFormError(null)
    if (selectedGames.some((selected) => selected.appId === game.appId)) {
      setNameQuery('')
      return
    }
    if (selectedGames.length >= MAX_SELECTED_GAMES) {
      setFormError(`Se admiten como máximo ${MAX_SELECTED_GAMES} juegos por análisis.`)
      return
    }
    setSelectedGames([...selectedGames, game])
    setNameQuery('')
  }

  function removeGame(appId: number) {
    setSelectedGames(selectedGames.filter((game) => game.appId !== appId))
  }

  function handleNameKeyDown(event: KeyboardEvent<HTMLInputElement>) {
    if (event.key !== 'Enter') {
      return
    }
    if (directAppId !== null) {
      event.preventDefault()
      addGame({ appId: directAppId, name: null })
      return
    }
    if (searchActive && suggestions.length > 0) {
      event.preventDefault()
      const first = suggestions[0]
      addGame({ appId: first.appId, name: first.name })
    }
  }

  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()

    if (mode === 'steamId') {
      const trimmed = steamIdInput.trim()
      if (!/^\d{17}$/.test(trimmed)) {
        setFormError('El SteamID debe ser un SteamID64 numérico de 17 dígitos.')
        return
      }
      setFormError(null)
      setAnalyzedNames({})
      setSearch({ mode: 'steamId', value: trimmed, days })
      return
    }

    if (selectedGames.length === 0) {
      if (directAppId !== null) {
        const game: SelectedGame = { appId: directAppId, name: null }
        setSelectedGames([game])
        setNameQuery('')
        setFormError(null)
        setAnalyzedNames({})
        setSearch({ mode: 'appIds', value: String(game.appId), days })
        return
      }
      setFormError(
        trimmedNameQuery.length > 0
          ? 'Selecciona un juego de las sugerencias (o pulsa Intro para añadir el primero).'
          : 'Busca un juego por su nombre y selecciónalo de las sugerencias.',
      )
      return
    }

    const names: Record<number, string> = {}
    for (const game of selectedGames) {
      if (game.name) {
        names[game.appId] = game.name
      }
    }
    setFormError(null)
    setAnalyzedNames(names)
    setSearch({
      mode: 'appIds',
      value: selectedGames.map((game) => game.appId).join(','),
      days,
    })
  }

  const totalPatches = data?.games.reduce((sum, game) => sum + game.patches.length, 0) ?? 0

  return (
    <section className="w-full max-w-4xl space-y-6">
      <div className="space-y-1 text-center">
        <h1 className="text-2xl font-semibold text-slate-100">Resumen de parches</h1>
        <p className="text-sm text-slate-400">
          Notas de parche recientes de tus juegos, limpias y resumidas automáticamente.
        </p>
      </div>

      <form
        onSubmit={handleSubmit}
        className="rounded-2xl border border-slate-800 bg-slate-900/60 p-5 shadow-lg"
      >
        <div className="flex flex-wrap items-start gap-4">
          <div role="group" aria-labelledby="patch-mode-label">
            <span
              id="patch-mode-label"
              className="mb-1 block text-xs leading-4 font-medium text-slate-400"
            >
              Buscar por
            </span>
            <div className="inline-flex h-10 items-center rounded-lg border border-slate-700 bg-slate-950/60 p-1">
              {(Object.keys(MODE_LABELS) as UiMode[]).map((option) => (
                <button
                  key={option}
                  type="button"
                  aria-pressed={mode === option}
                  onClick={() => handleModeChange(option)}
                  className={`h-8 rounded-md px-3 text-sm leading-none transition ${
                    mode === option
                      ? 'bg-sky-600 text-white'
                      : 'text-slate-300 hover:bg-slate-800'
                  }`}
                >
                  {MODE_LABELS[option]}
                </button>
              ))}
            </div>
          </div>

          {mode === 'name' ? (
            <div className="relative min-w-[260px] flex-1">
              <label
                htmlFor="patch-search-name"
                className="mb-1 block text-xs leading-4 font-medium text-slate-400"
              >
                Nombre del juego
              </label>
              <input
                id="patch-search-name"
                type="text"
                role="combobox"
                aria-expanded={showDropdown}
                aria-controls="game-search-suggestions"
                aria-autocomplete="list"
                autoComplete="off"
                value={nameQuery}
                onChange={(event) => setNameQuery(event.target.value)}
                onKeyDown={handleNameKeyDown}
                placeholder="Left 4 Dead 2, Geometry Dash…"
                className="h-10 w-full rounded-lg border border-slate-700 bg-slate-950/60 px-3 text-sm text-slate-100 placeholder:text-slate-600 focus:border-sky-500 focus:outline-none"
              />
              {showDropdown && (
                <ul
                  id="game-search-suggestions"
                  role="listbox"
                  className="absolute z-20 mt-1 max-h-72 w-full overflow-auto rounded-lg border border-slate-700 bg-slate-900 shadow-xl"
                >
                  {directAppId !== null && (
                    <li role="option" aria-selected={false}>
                      <button
                        type="button"
                        onMouseDown={(event) => event.preventDefault()}
                        onClick={() => addGame({ appId: directAppId, name: null })}
                        className="flex w-full items-center px-3 py-2 text-left text-sm text-slate-200 hover:bg-slate-800"
                      >
                        Añadir App ID <span className="mx-1 font-mono text-sky-300">{directAppId}</span>{' '}
                        directamente
                      </button>
                    </li>
                  )}

                  {searching && (
                    <li className="px-3 py-2 text-sm text-slate-400">Buscando juegos…</li>
                  )}

                  {searchActive && !searching && gameSearch.isError && (
                    <li className="px-3 py-2 text-sm text-red-300">{gameSearch.error.message}</li>
                  )}

                  {searchActive &&
                    !searching &&
                    !gameSearch.isError &&
                    suggestions.length === 0 && (
                      <li className="px-3 py-2 text-sm text-slate-400">
                        Sin resultados en la tienda de Steam.
                      </li>
                    )}

                  {suggestions.map((result) => (
                    <li key={result.appId} role="option" aria-selected={false}>
                      <button
                        type="button"
                        onMouseDown={(event) => event.preventDefault()}
                        onClick={() => addGame({ appId: result.appId, name: result.name })}
                        className="flex w-full items-center gap-3 px-3 py-2 text-left text-sm hover:bg-slate-800"
                      >
                        {result.imageUrl ? (
                          <img
                            src={result.imageUrl}
                            alt=""
                            loading="lazy"
                            className="h-9 w-16 rounded object-cover"
                          />
                        ) : (
                          <span className="flex h-9 w-16 items-center justify-center rounded bg-slate-800 text-[10px] text-slate-500">
                            Sin imagen
                          </span>
                        )}
                        <span className="min-w-0 flex-1">
                          <span className="block truncate text-slate-100">{result.name}</span>
                          <span className="block font-mono text-xs text-slate-400">
                            App {result.appId}
                          </span>
                        </span>
                      </button>
                    </li>
                  ))}
                </ul>
              )}
              <p className="mt-1 text-xs text-slate-500">
                Escribe el nombre y elige una sugerencia. Pulsa Intro para añadir la primera.
              </p>
            </div>
          ) : (
            <div className="min-w-[260px] flex-1">
              <label
                htmlFor="patch-search-steamid"
                className="mb-1 block text-xs leading-4 font-medium text-slate-400"
              >
                SteamID64 (17 dígitos)
              </label>
              <input
                id="patch-search-steamid"
                type="text"
                inputMode="numeric"
                autoComplete="off"
                value={steamIdInput}
                onChange={(event) => setSteamIdInput(event.target.value)}
                placeholder="7656119…"
                className="h-10 w-full rounded-lg border border-slate-700 bg-slate-950/60 px-3 text-sm text-slate-100 placeholder:text-slate-600 focus:border-sky-500 focus:outline-none"
              />
            </div>
          )}

          <div>
            <label
              htmlFor="patch-search-days"
              className="mb-1 block text-xs leading-4 font-medium text-slate-400"
            >
              Días
            </label>
            <select
              id="patch-search-days"
              value={days}
              onChange={(event) => setDays(Number(event.target.value))}
              className="h-10 rounded-lg border border-slate-700 bg-slate-950/60 px-3 text-sm text-slate-100 focus:border-sky-500 focus:outline-none"
            >
              {DAY_OPTIONS.map((option) => (
                <option key={option} value={option}>
                  Últimos {option} días
                </option>
              ))}
            </select>
          </div>

          <div>
            <span
              aria-hidden="true"
              className="mb-1 block text-xs leading-4 font-medium invisible"
            >
              Acción
            </span>
            <button
              type="submit"
              disabled={isFetching}
              className="h-10 rounded-lg bg-sky-600 px-4 text-sm font-medium text-white transition hover:bg-sky-500 disabled:cursor-not-allowed disabled:opacity-50"
            >
              {isFetching ? 'Analizando…' : 'Analizar'}
            </button>
          </div>
        </div>

        {mode === 'name' && selectedGames.length > 0 && (
          <div className="mt-4">
            <p className="mb-2 text-xs font-medium text-slate-400">
              Juegos seleccionados ({selectedGames.length})
            </p>
            <ul className="flex flex-wrap gap-2">
              {selectedGames.map((game) => (
                <li
                  key={game.appId}
                  className="flex items-center gap-2 rounded-full border border-slate-700 bg-slate-950/70 py-1 pr-1 pl-3 text-sm text-slate-200"
                >
                  <span>{game.name ?? `App ${game.appId}`}</span>
                  <span className="font-mono text-xs text-slate-500">#{game.appId}</span>
                  <button
                    type="button"
                    onClick={() => removeGame(game.appId)}
                    aria-label={`Quitar ${game.name ?? game.appId}`}
                    className="flex h-5 w-5 items-center justify-center rounded-full text-slate-400 transition hover:bg-slate-800 hover:text-slate-100"
                  >
                    ×
                  </button>
                </li>
              ))}
            </ul>
          </div>
        )}

        {formError && (
          <p role="alert" className="mt-3 text-sm text-red-300">
            {formError}
          </p>
        )}

        {mode === 'steamId' && (
          <p className="mt-3 text-xs text-slate-500">
            Se analizarán los 10 juegos con actividad más reciente, en ese orden. En otras cuentas
            el orden se aproxima con la actividad de las últimas 2 semanas. El perfil de Steam
            debe ser público.
          </p>
        )}
      </form>

      {search === null && !showPending && (
        <div className="rounded-2xl border border-dashed border-slate-800 p-8 text-center text-sm text-slate-400">
          Busca un juego por su nombre (por ejemplo <span className="text-slate-300">Left 4 Dead 2</span>)
          y añádelo con las sugerencias, o introduce tu SteamID64 y pulsa{' '}
          <span className="text-slate-300">Analizar</span>.
        </div>
      )}

      {showPending && (
        <div className="rounded-2xl border border-slate-800 bg-slate-900/40 p-8 text-center text-sm text-slate-400">
          Consultando notas de parche…
        </div>
      )}

      {search !== null && !isPending && error && (
        <div className="rounded-2xl border border-red-900/70 bg-red-950/40 p-4 text-sm text-red-200">
          <p className="font-medium">No se han podido obtener los parches.</p>
          <p className="mt-1 text-red-300/80">{error.message}</p>
          {error instanceof ApiError && error.status === 0 && (
            <p className="mt-2 text-red-300/70">
              ¿Está el backend arrancado en <code>http://localhost:8080</code>?
            </p>
          )}
        </div>
      )}

      {search !== null && !isPending && !error && data && (
        <div className="space-y-4">
          <div className="flex flex-wrap items-center justify-between gap-2 text-xs text-slate-400">
            <span>
              {totalPatches} {totalPatches === 1 ? 'nota' : 'notas'} en {data.games.length}{' '}
              {data.games.length === 1 ? 'juego' : 'juegos'} · últimos {data.days} días
            </span>
            <span>
              {data.attribution} · generado el{' '}
              {dateTimeFormatter.format(new Date(data.generatedAt))}
            </span>
          </div>

          {data.note && (
            <p className="rounded-2xl border border-sky-900/70 bg-sky-950/40 p-4 text-sm text-sky-200">
              {data.note}
            </p>
          )}

          {data.games.length === 0 && !data.note && (
            <div className="rounded-2xl border border-dashed border-slate-800 p-8 text-center text-sm text-slate-400">
              No hay juegos que analizar.
            </div>
          )}

          {data.games.map((game) => {
            const title = game.name ?? analyzedNames[game.appId] ?? `App ${game.appId}`
            const storeUrl = `https://store.steampowered.com/app/${game.appId}/`
            return (
              <section
                key={game.appId}
                className="rounded-2xl border border-slate-800 bg-slate-900/50 p-5"
              >
                <header className="flex flex-wrap items-center justify-between gap-2">
                  <div className="flex flex-wrap items-center gap-2">
                    <h3 className="text-lg font-semibold text-slate-100">{title}</h3>
                    {game.familyShared && (
                      <span
                        title="Prestado mediante Steam Families (no es de esta cuenta)"
                        className="rounded-full border border-violet-800/80 bg-violet-950/50 px-2 py-0.5 text-xs text-violet-300"
                      >
                        Biblioteca familiar
                      </span>
                    )}
                  </div>
                  <div className="flex items-center gap-3 text-xs text-slate-400">
                    <span className="font-mono">App {game.appId}</span>
                    <a
                      href={storeUrl}
                      target="_blank"
                      rel="noopener noreferrer"
                      className="text-sky-400 transition hover:text-sky-300 hover:underline"
                    >
                      Ver en Steam ↗
                    </a>
                  </div>
                </header>

                {game.note && (
                  <p className="mt-3 rounded-lg border border-amber-900/70 bg-amber-950/30 p-3 text-sm text-amber-200">
                    {game.note}
                  </p>
                )}

                {!game.note && game.patches.length === 0 && (
                  <p className="mt-3 text-sm text-slate-400">
                    Sin notas de parche en los últimos {data.days} días.
                  </p>
                )}

                {game.patches.length > 0 && (
                  <div className="mt-3 space-y-3">
                    {game.patches.map((patch) => (
                      <PatchCard key={patch.gid || `${game.appId}-${patch.url}`} patch={patch} />
                    ))}
                  </div>
                )}
              </section>
            )
          })}
        </div>
      )}
    </section>
  )
}
