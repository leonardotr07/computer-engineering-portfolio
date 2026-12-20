import { PatchNewsPage } from './features/patchnews/PatchNewsPage'

export default function App() {
  return (
    <div className="flex min-h-screen flex-col">
      <header className="border-b border-slate-800/80 bg-slate-900/50">
        <div className="mx-auto flex w-full max-w-5xl items-center gap-3 px-6 py-5">
          <span
            aria-hidden="true"
            className="flex h-9 w-9 items-center justify-center rounded-xl bg-sky-500/15 text-lg font-bold text-sky-400"
          >
            S
          </span>
          <div>
            <p className="text-lg leading-tight font-semibold">SteamKit</p>
            <p className="text-sm text-slate-400">Herramientas para Steam y videojuegos</p>
          </div>
        </div>
      </header>

      <main className="mx-auto flex w-full max-w-5xl flex-1 flex-col items-center gap-6 px-6 py-12">
        <PatchNewsPage />
      </main>

      <footer className="border-t border-slate-800/80 py-4 text-center text-xs text-slate-500">
        Datos de Steam · Proyecto no afiliado a Valve Corporation
      </footer>
    </div>
  )
}
