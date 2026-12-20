import type { PatchItem } from './types'

const dateFormatter = new Intl.DateTimeFormat('es-ES', {
  dateStyle: 'medium',
  timeStyle: 'short',
})

function formatDate(iso: string): string {
  const parsed = new Date(iso)
  return Number.isNaN(parsed.getTime()) ? iso : dateFormatter.format(parsed)
}

interface PatchCardProps {
  patch: PatchItem
}

export function PatchCard({ patch }: PatchCardProps) {
  return (
    <article className="rounded-xl border border-slate-800 bg-slate-950/50 p-4">
      <div className="flex flex-wrap items-center gap-2 text-xs text-slate-400">
        <time dateTime={patch.publishedAt}>{formatDate(patch.publishedAt)}</time>
        {patch.automatic && (
          <span className="rounded-full border border-sky-800/80 bg-sky-950/50 px-2 py-0.5 text-sky-300">
            Resumen automático
          </span>
        )}
        {patch.truncated && (
          <span className="rounded-full border border-slate-700 bg-slate-900 px-2 py-0.5 text-slate-400">
            Recortado
          </span>
        )}
      </div>

      <h4 className="mt-2 text-base font-semibold text-slate-100">
        <a
          href={patch.url}
          target="_blank"
          rel="noopener noreferrer"
          className="transition hover:text-sky-400 hover:underline"
        >
          {patch.title}
        </a>
      </h4>

      <p className="mt-2 text-sm leading-relaxed text-slate-300">{patch.summary}</p>

      <a
        href={patch.url}
        target="_blank"
        rel="noopener noreferrer"
        className="mt-3 inline-block text-sm text-sky-400 transition hover:text-sky-300 hover:underline"
      >
        Ver noticia original ↗
      </a>
    </article>
  )
}
