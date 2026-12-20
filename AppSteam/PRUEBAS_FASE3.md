# Pruebas manuales — Fase 3 (Resumen de parches)

Casos para probar a mano el endpoint `GET /api/v1/patches`, la búsqueda de juegos
`GET /api/v1/games/search` y la vista de parches.

## 1. Preparación

1. Comprueba que `AppSteam\.env` tiene `STEAM_API_KEY` (solo hace falta para el modo `steamId`).
2. Arranca el backend:

   ```powershell
   cd D:\Mis-proyectos\AppSteam\backend
   .\gradlew.bat bootRun
   ```

3. En otra terminal, arranca el frontend:

   ```powershell
   cd D:\Mis-proyectos\AppSteam\frontend
   npm run dev
   ```

   Backend en `http://localhost:8080`, frontend en `http://localhost:5173`.
   Los comandos `curl.exe` de abajo se pueden lanzar desde cualquier terminal.

## 2. Casos de API (backend)

### Caso 1 — Varios App IDs válidos (200)

```powershell
curl.exe -s "http://localhost:8080/api/v1/patches?appIds=730,570,440&days=30"
```

Esperado:

- HTTP 200.
- `attribution: "Datos de Steam"`, `days: 30`, `generatedAt` en ISO UTC.
- `games` con un elemento por App ID (`appId` 730, 440 y 570).
- En modo `appIds` el nombre no se conoce: `name: null` (el frontend muestra el nombre si
  lo obtuvo del buscador).
- Hasta 5 `patches` por juego (`maxPatchesPerGame`), ordenadas de más reciente a más antigua.
- Los juegos se ordenan por la fecha de su noticia más reciente (descendente).
- Cada patch trae `title`, `url`, `publishedAt`, `summary` sin HTML/BBCode, `truncated` y
  `automatic: true`.
- Si un resumen se recorta, termina en `…` y `truncated` es `true`.
- Si una noticia no tiene contenido, `summary` es `"Sin contenido disponible en esta noticia."`.

### Caso 2 — Un App ID y otro rango de días

```powershell
curl.exe -s "http://localhost:8080/api/v1/patches?appIds=730&days=90"
```

Esperado: 200, `days: 90`, notas de los últimos 90 días.

### Caso 3 — Validaciones (400 `bad_request`)

Cada uno debe devolver HTTP 400 con `"error": "bad_request"` y un `message` claro:

```powershell
# Sin parámetros
curl.exe -i "http://localhost:8080/api/v1/patches"

# appIds y steamId a la vez
curl.exe -i "http://localhost:8080/api/v1/patches?appIds=730&steamId=76561197960287930"

# App ID no numérico
curl.exe -i "http://localhost:8080/api/v1/patches?appIds=abc"

# Lista vacía de appIds
curl.exe -i "http://localhost:8080/api/v1/patches?appIds=,,,"

# Más de 20 App IDs (el límite por defecto es 20)
curl.exe -i "http://localhost:8080/api/v1/patches?appIds=1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21"

# SteamID que no es numérico de 17 dígitos
curl.exe -i "http://localhost:8080/api/v1/patches?steamId=123"

# days fuera de rango (1..90)
curl.exe -i "http://localhost:8080/api/v1/patches?appIds=730&days=0"
curl.exe -i "http://localhost:8080/api/v1/patches?appIds=730&days=91"
```

### Caso 4 — Fallo parcial (200 con `note`)

```powershell
curl.exe -s "http://localhost:8080/api/v1/patches?appIds=730,999999999&days=30"
```

Esperado: HTTP 200; el juego 730 trae sus notas y el 999999999 trae `patches: []` y
`note: "No se pudieron obtener noticias de Steam para este juego"`.

### Caso 5 — Fallo total (502)

```powershell
curl.exe -i "http://localhost:8080/api/v1/patches?appIds=999999999"
```

Esperado: HTTP 502 con:

```json
{"message":"No se pudieron obtener noticias de Steam para ningun juego","error":"steam_unavailable"}
```

### Caso 6 — Caché Caffeine (logs)

1. Reinicia el backend para vaciar la caché.
2. Lanza dos veces la misma petición:

   ```powershell
   curl.exe -s "http://localhost:8080/api/v1/patches?appIds=730&days=30"
   curl.exe -s "http://localhost:8080/api/v1/patches?appIds=730&days=30"
   ```

Esperado en la consola del backend:

- Solo aparece **una** línea `Cache miss: solicitando noticias a Steam appId=730 count=10`
  (la clave de caché es el `appId`).
- La segunda petición responde bastante más rápido.

### Caso 7 — Modo `steamId` (biblioteca del usuario y orden por último jugado)

Necesitas tu **SteamID64** (17 dígitos; aparece en la URL de tu perfil como
`https://steamcommunity.com/profiles/7656119...`) y que tu biblioteca de Steam sea **pública**
(Perfil → Editar perfil → Privacidad → Detalles del juego: Público).

```powershell
curl.exe -s "http://localhost:8080/api/v1/patches?steamId=7656119XXXXXXXXXX&days=30"
```

Esperado:

- HTTP 200.
- `games` con hasta 10 juegos, **en orden de último jugado**: con la cuenta dueña de la API key
  (`rtime_last_played` descendente) el último juego que abriste en Steam sale primero. Para
  otras cuentas Steam omite `rtime_last_played`; entonces el backend usa
  `GetRecentlyPlayedGames` y ordena por tiempo jugado en las últimas 2 semanas
  (`playtime_2weeks` descendente), una aproximación al último jugado, y devuelve un `note`
  general indicándolo.
- Prueba de orden: abre Left 4 Dead 2 y luego Geometry Dash; tras sincronizar con Steam,
  Geometry Dash debe salir antes que Left 4 Dead 2 aunque L4D2 tenga una noticia más reciente.
- Cada juego trae `name` con el nombre real y sus `patches` del periodo; si un juego no tiene
  notas recientes, mantiene su posición con `patches: []`.
- Se incluyen los juegos prestados de la biblioteca familiar que la cuenta haya jugado: el
  backend envía `include_family_licenses=1` a `GetOwnedGames`, Steam los devuelve con
  `family_shared: true` y la respuesta los marca con `familyShared: true`. Remote Play Together
  no cuenta como préstamo familiar en la cuenta invitada.
- Si la cuenta no expone actividad reciente (`GetRecentlyPlayedGames` vacío), la respuesta trae
  `games: []` y un `note` general explicando que Steam no expone actividad visible (revisar en
  Steam que Detalles del juego y Tiempo de juego sean públicos).
- `days` por defecto es 30; en la UI se elige 7/30/90.

Prueba también con un perfil privado o inexistente (por ejemplo un SteamID válido de 17 dígitos
que no exista):

```powershell
curl.exe -i "http://localhost:8080/api/v1/patches?steamId=76561197960287999"
```

Esperado: HTTP 400 con
`"message":"El perfil de Steam no es publico o no tiene juegos visibles"`.

> Nota: los mensajes de error del backend se muestran sin tildes a propósito.

### Caso 8 — Búsqueda de juegos por nombre (200 / 400 / 502)

```powershell
curl.exe -s "http://localhost:8080/api/v1/games/search?q=left%204%20dead%202"
```

Esperado:

- HTTP 200 con `{"query":"left 4 dead 2","results":[...]}`.
- Cada resultado trae `appId`, `name` y `imageUrl`; el primero es
  `appId: 550`, `name: "Left 4 Dead 2"`.
- Se filtran elementos que no son apps (paquetes `sub`), duplicados y campos vacíos, y se
  limita a 8 resultados (`GAME_SEARCH_MAX_RESULTS`).
- Steam Store puede devolver también DLC o packs cuyo `type` es `app`; elige la sugerencia
  correcta en la UI.

Validaciones (400 `bad_request`):

```powershell
# Falta q
curl.exe -i "http://localhost:8080/api/v1/games/search"

# Menos de 2 caracteres
curl.exe -i "http://localhost:8080/api/v1/games/search?q=a"

# Más de 80 caracteres
curl.exe -i "http://localhost:8080/api/v1/games/search?q=xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
```

Caché: ejecuta dos veces la misma búsqueda (reiniciando antes el backend o con un término
nuevo) y comprueba en logs que solo hay una línea
`Cache miss: buscando en Steam Store term=...`; la clave de caché es el término en minúsculas.

Si Steam Store falla (500/red), el endpoint responde HTTP 502 con
`"error": "steam_unavailable"`.

## 3. Casos de UI (navegador)

Abre `http://localhost:5173`.

1. **Estado inicial**: se ve el título "Resumen de parches", el formulario con el toggle
   `Por nombre` / `Steam ID` (por defecto `Por nombre`), el selector de días (7/30/90) y el
   texto de ayuda. No hay petición todavía.
2. **Buscar por nombre**:
   - Escribe `left 4 dead` en "Nombre del juego"; tras ~300 ms aparece el desplegable
     "Buscando juegos…" y luego sugerencias con miniatura, nombre y App ID.
   - Haz clic en `Left 4 Dead 2` (App 550): se añade como chip y el campo se vacía.
   - Escribe `geometry dash`, pulsa `Intro` y se añade la primera sugerencia (Geometry Dash,
     App 322170) sin lanzar el análisis.
   - Añade un tercero y quita algún chip con `×`; no se permiten duplicados.
   - Pulsa `Analizar`: se consulta `/api/v1/patches?appIds=550,322170&days=30` y las tarjetas
     muestran el nombre real del juego (gracias al nombre obtenido en el buscador), no solo
     `App 550`.
3. **App ID directo**: en `Por nombre` escribe `730`; aparece la opción
   "Añadir App ID 730 directamente" y al pulsar `Intro` o `Analizar` se analiza ese ID sin
   pasar por el buscador.
4. **Validaciones en cliente**:
   - Pulsa `Analizar` con el campo vacío y sin chips → "Busca un juego por su nombre y
     selecciónalo de las sugerencias.".
   - Escribe `left` y pulsa `Analizar` sin elegir sugerencia → "Selecciona un juego de las
     sugerencias (o pulsa Intro para añadir el primero).".
   - Cambia a `Steam ID`: se limpian campo, chips y resultados.
   - Escribe `123` y pulsa `Analizar` → "El SteamID debe ser un SteamID64 numérico de 17 dígitos.".
5. **Resultados de parches**:
   - Cabecera con número de notas/juegos, atribución "Datos de Steam" y fecha de generación.
   - Una tarjeta por juego con su título, `App <id>` y enlace "Ver en Steam ↗" (abre la tienda).
   - Por cada nota: fecha en español, badge "Resumen automático" (y "Recortado" si aplica),
     título enlazado a Steam, resumen sin etiquetas HTML y enlace "Ver noticia original ↗".
   - Los enlaces abren en pestaña nueva.
6. **Error del backend**:
   - En `Por nombre`, añade el App ID directo `999999999` y analiza → tarjeta roja
     "No se han podido obtener los parches." con el mensaje del backend (502).
   - Con un `steamId` válido pero perfil privado → tarjeta roja con el mensaje de perfil no
     público (400).
   - Si paras el backend y buscas → "No se ha podido conectar con el backend" y la pista de
     `http://localhost:8080`.
   - Búsqueda de nombre sin resultados (p. ej. `zzzzzzzz`) → "Sin resultados en la tienda de Steam.".
7. **Fallo parcial**: añade `Left 4 Dead 2` desde el buscador y el App ID directo
   `999999999`, analiza → notas de 550 y aviso ámbar en el 999999999.
8. **Juego sin notas recientes**: busca con `Últimos 7 días` un juego poco actualizado → su
   tarjeta muestra "Sin notas de parche en los últimos 7 días.".
9. **Modo Steam ID**: con tu SteamID64 y perfil público se muestran hasta 10 juegos con su
   nombre real, ordenados por último jugado (el último que abriste en Steam, primero); los
   juegos prestados de la biblioteca familiar aparecen con la etiqueta "Biblioteca familiar".
   Con otra cuenta de la familia cuyo perfil no es el dueño de la API key, el orden se aproxima
   con la actividad de las últimas 2 semanas y se muestra un aviso azul indicándolo; si esa
   cuenta no expone actividad reciente, aparece el aviso y no se listan juegos. Con perfil
   privado, el error explicativo.
10. **Días**: repite la misma búsqueda con 7, 30 y 90 días y comprueba que cambian las notas y
    el texto "últimos N días". (El frontend reutiliza caché de TanStack Query si repites
    exactamente la misma búsqueda.)

## 4. Tests automáticos

```powershell
cd D:\Mis-proyectos\AppSteam\backend
.\gradlew.bat test
```

- Todo debe quedar en verde (53 tests).
- Informe HTML: `backend/build/reports/tests/test/index.html`.
- Cubren la Fase 3: `HttpSteamClientTest` (WireMock: parámetros, `include_family_licenses`,
  `GetRecentlyPlayedGames`, sin API key en news y búsqueda, perfil privado),
  `NewsSummarizerTest` (HTML/BBCode, bullets, truncado), `PatchNewsServiceTest` (filtros,
  orden, límites, fallo parcial/total, steamId, orden por último jugado, biblioteca familiar,
  fallback de actividad reciente y cuenta sin actividad, validaciones),
  `PatchNewsIntegrationTest` (Controller → Service → Caché → WireMock, 400/502, caché, orden
  de biblioteca y fallback de actividad reciente en modo steamId), `GameSearchServiceTest`
  (filtrado/duplicados/límite y validaciones) y `GameSearchIntegrationTest` (búsqueda por
  nombre, caché y errores).

Frontend:

```powershell
cd D:\Mis-proyectos\AppSteam\frontend
npm run build
npm run lint
```
