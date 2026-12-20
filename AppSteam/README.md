# AppSteam

Herramientas para Steam y videojuegos. El brief completo (ideas, arquitectura, decisiones técnicas y de despliegue) está en [`CONTEXTO.md`](./CONTEXTO.md).

## Estructura

```
AppSteam/
├── CONTEXTO.md      # Brief del proyecto
├── .gitignore
├── .env.example     # Plantilla de variables (copia a .env, que no se versiona)
├── PRUEBAS_FASE3.md # Casos de prueba manuales de la Fase 3
├── backend/         # Spring Boot 4.2.1 + Gradle 9.9 (bytecode Java 21)
└── frontend/        # React 19 + Vite 8 + TypeScript 7 + Tailwind 4 + TanStack Query
```

## Primera idea a implementar

**Idea 17 — "Resumen de parches"**: recoge notas de parche recientes de los juegos seguidos vía Steam Web API (`GetNewsForApp`) y las muestra resumidas en 3–4 líneas.

## Arranque local

```powershell
# Backend (http://localhost:8080)
# El backend lee AppSteam/.env automáticamente vía spring.config.import
cd backend
.\gradlew.bat bootRun

# Comprobaciones
#   GET http://localhost:8080/api/v1/ping       -> {"status":"ok",...}
#   GET http://localhost:8080/actuator/health   -> {"status":"UP"}
#   Swagger UI: http://localhost:8080/swagger-ui.html

# Tests
.\gradlew.bat test

# Frontend (http://localhost:5173, con proxy /api -> :8080)
cd frontend
npm install        # solo la primera vez
npm run dev        # abre la vista "Resumen de parches" en el navegador
npm run build      # tsc -b && vite build -> dist/
npm run lint       # oxlint
```

### Endpoint de la Fase 3

`GET /api/v1/patches` — notas de parche de uno o varios juegos, limpias y resumidas
(heurística sin LLM, caché Caffeine por `appId`).

```powershell
# Por App IDs (máx. 20, days 1..90, por defecto 30) - orden por noticia más reciente
curl.exe -s "http://localhost:8080/api/v1/patches?appIds=730,570,440&days=30"

# Por SteamID64 (17 dígitos, perfil público): top 10 juegos con actividad más reciente,
# en ese orden, incluidos los prestados (Steam Families)
curl.exe -s "http://localhost:8080/api/v1/patches?steamId=7656119XXXXXXXXXX&days=30"

# Buscar juegos por nombre en la tienda de Steam (para obtener App IDs desde la UI)
curl.exe -s "http://localhost:8080/api/v1/games/search?q=left%204%20dead%202"
```

- `200`: `attribution`, `generatedAt`, `days`, `games[]` (`appId`, `name`, `patches[]`, `note`,
  `familyShared`), `note` general. En modo `steamId` se pide `include_family_licenses=1` a Steam
  y los juegos prestados de la biblioteca familiar se marcan con `familyShared: true`.
  Si `GetOwnedGames` trae `rtime_last_played` (cuenta dueña de la API key) se ordena por último
  jugado exacto; para otras cuentas Steam omite esa fecha y se usa
  `IPlayerService/GetRecentlyPlayedGames` como aproximación (actividad de las últimas 2 semanas),
  con `note` explicándolo. Si no hay actividad reciente visible, `games` viene vacío con un
  aviso en `note` en lugar de mostrar juegos arbitrarios.
- `400`: parámetros inválidos, perfil privado/inexistente o `appIds`/`steamId` incorrectos.
- `502`: Steam no respondió para ningún juego (`error: "steam_unavailable"`).
- Fallo parcial: `200` con `note` en el juego afectado.
- En la UI se busca por nombre con sugerencias (autocompletado vía `/api/v1/games/search`) y
  se pueden seleccionar varios juegos antes de analizar.
- Casos de prueba manuales paso a paso en [`PRUEBAS_FASE3.md`](./PRUEBAS_FASE3.md).

> En produccion el frontend usa `VITE_API_BASE_URL` (ver `frontend/.env.example`).
> El frontend nunca conoce `STEAM_API_KEY` ni llama a Steam directamente.

## Secretos

- `STEAM_API_KEY` y `DATABASE_URL` **nunca** se commitean.
- En local: variables de entorno o `backend/src/main/resources/application-local.yml` (ignorado por git).
- En producción: variables de entorno de Render. El frontend (Vercel) solo conoce `VITE_API_BASE_URL`.
- La API key se obtiene en <https://steamcommunity.com/dev/apikey>.

## Reglas clave (resumen de §8.3 de CONTEXTO.md)

- **React nunca llama a Steam directamente**: el backend Spring Boot es el único cliente.
- `appdetails` devuelve JSON con clave dinámica → se parsea con `Map<String, JsonNode>` comprobando `success`.
- Caché (Caffeine + Postgres) y throttler obligatorios para `appdetails`.
- Aviso de atribución "Datos de Steam" en el pie.
