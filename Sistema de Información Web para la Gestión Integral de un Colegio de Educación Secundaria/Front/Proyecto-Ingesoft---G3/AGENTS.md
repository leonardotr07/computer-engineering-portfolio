# AGENTS.md

## Where to work
- The app lives in `frontend/`, not the repo root. The root `package-lock.json` is empty; run all npm commands from `frontend/`.
- Scripts (`frontend/package.json`): `npm ci`, `npm run dev` (alias `desarrollo`, Vite on `:5173`), `npm run build` (`construir`), `npm run preview` (`previsualizar`), `npm test` (`vitest run`), `npm run test:watch`.
- There is no lint, typecheck, CI, pre-commit, or codegen config. `npm run build` is the broadest available static check.

## Env / backend vs mocks
- `frontend/.env` is gitignored and there is no `.env.example` in the repo. The local file sets `VITE_URL_BASE_API=http://localhost:8080/api/v1` and `VITE_USAR_MOCK=false`; create it locally when needed.
- Trust `src/shared/api/configuracionApi.js`, not stale comments/READMEs: `USAR_MOCK` is true only when `VITE_USAR_MOCK === 'true'`; there is no default-true behavior. Services branch on that single flag — don't add another mock switch.
- In dev, API calls always use same-origin `/api/v1`; `vite.config.js` proxies `/api` and `/api/v1` to the origin of `VITE_URL_BASE_API` and strips the `origin` header. Production uses the full configured URL.

## Architecture that isn't obvious
- Entry chain: `index.html` (`#raiz`) → `src/principal.jsx` → `src/Aplicacion.jsx` → `src/app/EnrutadorAplicacion.jsx` → `src/app/rutas/index.jsx`. Router, `AuthProvider`, and design tokens are wired at the router.
- Feature routes are auto-discovered via `import.meta.glob('../../features/*/routes.jsx', { eager: true })`. Each `src/features/<modulo>/routes.jsx` must default-export an array of `{ path, element, enLayout, rolesPermitidos, ... }`; invalid, duplicate, or reserved paths are skipped with a DEV console error.
- Sidebar items, role-based landing at `/`, titles, and breadcrumbs come from `src/app/navegacion/navegacion.config.js`. A feature route path must match a nav `ruta` to inherit metadata; unmatched nav items render "Módulo en construcción". Use `ROLES` from `src/shared/auth/roles.js` (`ADMINISTRADOR`, not `ADMIN`).
- Public paths (`/iniciar-sesion`, etc.) and session keys come from `src/shared/auth/constantesSesion.js`; import them instead of hardcoding.
- Session is a JWT in `sessionStorage` under `educoders.sesion` (`shared/auth/almacenSesion.js`). `AuthContext` configures the HTTP client in `useLayoutEffect`; pages must not fetch in `useLayoutEffect`. Never log token/password. `RutaProtegida` is UI-only and does not replace backend authorization.
- Use `shared/api/clienteHttp.js` `solicitar()` for backend calls: it never throws, returns `{ exitoso, datos, mensaje, ... }`, unwraps `datos`/`data`, dedupes concurrent GETs, supports `cacheMs`, and invalidates cache on writes. A 401 clears the session and redirects to login.
- Code and filenames are Spanish (camelCase JS, colocated `*.module.css`). Tokens live in `shared/styles/tokens.css`; global styles in `src/estilos.css`.

## Tests
- Colocated `*.test.js(x)`. Vitest + jsdom, `globals: false` (import `describe`/`it`/`expect`/`vi` explicitly). `src/test/setup.js` polyfills `<dialog>` and resets the URL after each test; timeouts are 15 s per test and 4 s for async utilities.
- Focus one file from `frontend/`: `npm test -- src/features/usuarios/services/usuariosService.test.js`. Add `--maxWorkers=1 --no-file-parallelism` if parallel workers hit memory limits. The full `npm test` is memory-heavy here and has OOM'd; prefer focused runs.

## Gotchas
- `frontend/vercel.json` rewrites every path to `/index.html` for BrowserRouter deep links; keep it when changing routing or deployment.
- Many code comments reference `docs/planes/*.md`; that `docs/` directory is not in this repo — don't chase it.
- `frontend/.vscode/launch.json` targets `http://localhost:8080`, but Vite dev runs on `:5173`.
- Feature-specific demo/integration notes live in `src/features/grados-secciones/README.md` (mock admin login, pending shared year-selector integration).
