import { useQuery } from '@tanstack/react-query'
import { apiFetch } from '../api/client'

interface PingResponse {
  status: string
  app: string
  time: string
}

/**
 * Placeholder de la Fase 2: comprueba que el frontend llega al backend
 * a traves del proxy de Vite. Se sustituira por la vista real en la Fase 3.
 */
export function PingStatus() {
  const { data, error, isPending, isFetching, refetch } = useQuery({
    queryKey: ['ping'],
    queryFn: () => apiFetch<PingResponse>('/ping'),
  })

  return (
    <section className="w-full max-w-md rounded-2xl border border-slate-800 bg-slate-900/60 p-6 shadow-lg">
      <div className="flex items-center justify-between gap-4">
        <h2 className="text-sm font-semibold tracking-wide text-slate-400 uppercase">
          Estado del backend
        </h2>
        <button
          type="button"
          onClick={() => void refetch()}
          disabled={isFetching}
          className="rounded-lg border border-slate-700 px-3 py-1 text-sm text-slate-200 transition hover:border-slate-500 hover:bg-slate-800 disabled:cursor-not-allowed disabled:opacity-50"
        >
          {isFetching ? 'Comprobando…' : 'Reintentar'}
        </button>
      </div>

      <div className="mt-4">
        {isPending && <p className="text-slate-400">Consultando /api/v1/ping…</p>}

        {isPending === false && error && (
          <div className="rounded-lg border border-red-900/70 bg-red-950/40 p-3 text-sm text-red-200">
            <p className="font-medium">No se ha podido consultar el backend.</p>
            <p className="mt-1 text-red-300/80">{error.message}</p>
            <p className="mt-2 text-red-300/70">
              ¿Está Spring Boot arrancado en <code>http://localhost:8080</code>?
            </p>
          </div>
        )}

        {isPending === false && !error && data && (
          <dl className="grid grid-cols-[auto_1fr] gap-x-4 gap-y-2 text-sm">
            <dt className="text-slate-400">status</dt>
            <dd className="font-mono text-emerald-400">{data.status}</dd>
            <dt className="text-slate-400">app</dt>
            <dd className="font-mono text-slate-100">{data.app}</dd>
            <dt className="text-slate-400">time</dt>
            <dd className="font-mono text-slate-300">{data.time}</dd>
          </dl>
        )}
      </div>
    </section>
  )
}
