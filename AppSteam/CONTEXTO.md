# Herramientas para Steam y videojuegos

> **Documento de ideación, arquitectura y alcance.**
> Sirve como brief completo para que una persona desarrolladora o una IA pueda entender el contexto, las ideas evaluadas, las cinco ideas seleccionadas, las decisiones tecnológicas tomadas, la arquitectura, el despliegue y el orden recomendado de implementación. Todo lo aquí escrito es fruto de la conversación mantenida; no hay requisitos externos.

---

## Índice

1. [Contexto](#1-contexto)
2. [Objetivo del documento](#2-objetivo-del-documento)
3. [Criterios de selección aplicados](#3-criterios-de-selección-aplicados)
4. [Ideas seleccionadas](#4-ideas-seleccionadas)
5. [Infraestructura técnica compartida](#5-infraestructura-técnica-compartida)
6. [Comparativa y priorización](#6-comparativa-y-priorización)
7. [Orden recomendado de implementación](#7-orden-recomendado-de-implementación)
8. [Decisión tecnológica](#8-decisión-tecnológica)
9. [Arquitectura](#9-arquitectura)
10. [Base de datos (caché)](#10-base-de-datos-caché)
11. [Despliegue](#11-despliegue)
12. [Flujo de desarrollo local](#12-flujo-de-desarrollo-local)
13. [Riesgos y consideraciones transversales](#13-riesgos-y-consideraciones-transversales)
14. [Próximos pasos](#14-próximos-pasos)
15. [Anexo A — Catálogo completo de ideas (40)](#anexo-a--catálogo-completo-de-ideas-40)

---

## 1. Contexto

El usuario quiere desarrollar un software relacionado con Steam y videojuegos. Las restricciones autoimpuestas son:

- **Original, pero no demasiado complicado** (proyecto personal / indie, probablemente solo).
- Debe poder construirse con la **Steam Web API** (gratuita) y datos públicos.
- Preferiblemente con **MVP pequeño** (una pantalla, una funcionalidad) para validar rápido.
- No se requiere acceso a datos privados ni infraestructura pesada.

Se generaron dos tandas de 20 ideas cada una (40 en total, ver [Anexo A](#anexo-a--catálogo-completo-de-ideas-40)). De la primera tanda el usuario mostró interés especial por las ideas **1 y 16**. De la segunda tanda seleccionó las ideas **4, 11 y 17**.

El conjunto final de trabajo es, por tanto:

| #  | Nombre                                        | Origen |
|----|-----------------------------------------------|--------|
| 1  | "¿A qué juego?" – Selector inteligente de backlog | Tanda 1 |
| 4  | "¿Puedo jugarlo?" – Chequeo de hardware en el navegador | Tanda 2 |
| 11 | "¿Qué jugamos todos?" – Selector grupal       | Tanda 2 |
| 16 | "Traductor de jerga de Steam" – Glosario colaborativo | Tanda 1 |
| 17 | "Resumen de parches"                          | Tanda 2 |

---

## 2. Objetivo del documento

- Dejar constancia de todas las ideas evaluadas para no perder contexto.
- Detallar las cinco ideas seleccionadas con flujo de usuario, datos necesarios, lógica clave, MVP y riesgos.
- Fijar la decisión tecnológica (**Java 21 + Spring Boot** para backend; **React + Vite** para frontend; **Vercel + Render + Postgres externo** para despliegue).
- Definir la arquitectura por capas pragmática y la estructura de proyecto.
- Proponer un orden de implementación realista.
- Servir de punto de partida accionable para empezar a programar.

---

## 3. Criterios de selección aplicados

1. **Viabilidad con la Steam Web API** (endpoints públicos, sin autenticación de usuario final).
2. **Alcance acotado**: una sola pantalla o una sola interacción principal.
3. **Valor claro para el usuario**: ahorra tiempo, resuelve una duda concreta o entretiene.
4. **Potencial de difusión** (boca a boca, compartir en redes) sin ser obligatorio.
5. **Bajo coste operativo**: sin servidores complejos, sin LLM obligatorio, sin scraping agresivo.

---

## 4. Ideas seleccionadas

### 4.1 Idea 1 — "¿A qué juego?" · Selector inteligente de backlog

**Descripción**

Aplicación web donde el usuario conecta su perfil de Steam y, en lugar de ver toda su biblioteca, responde dos o tres preguntas rápidas ("¿tengo 30 minutos o 3 horas?", "¿algo relajante o intenso?", opcionalmente "¿un jugador o multijugador?"). La app devuelve **3 juegos candidatos de su backlog** (juegos con poco o ningún tiempo jugado) ordenados por afinidad.

**Flujo de usuario**

1. Introducir Steam ID (o vanity URL) → validar que el perfil es público.
2. Responder 2–3 preguntas con botones grandes (sin formularios largos).
3. Ver 3 tarjetas de juego con portada, motivo de la recomendación y botón "Jugar" (enlace `steam://run/<appid>`).
4. Botón "Otra ronda" para volver a preguntar.

**Datos y endpoints necesarios**

- `IPlayerService/GetOwnedGames/v0001` → lista de juegos con `appid`, `name`, `playtime_forever`, `playtime_2weeks`.
- `store.steampowered.com/api/appdetails?appids=<id>` → `genres`, `categories`, `short_description`, `header_image`.
- **Tags comunitarias** ("Roguelike", "Metroidvania", "Relaxing", etc.): no vienen en `appdetails`. Opciones:
  - Scraping de la página de tienda (frágil).
  - API no oficial de SteamSpy (históricamente inestable).
  - **Alternativa recomendada para el MVP:** usar `genres` + `categories` + duración estimada por género (tabla propia) y dejar las tags comunitarias para una fase 2.

**Lógica clave**

- "Backlog" = juegos con `playtime_forever` bajo (p. ej. < 60 min) o 0.
- Bucket de tiempo: corto (< 1 h), medio (1–5 h), largo (> 5 h) → se aproxima con duración media por género o con datos de HowLongToBeat (capa opcional).
- Mood: mapear "relajante/intenso" a un conjunto de géneros y tags (p. ej. relajante → Puzzle, Simulation, Casual, "Relaxing"; intenso → Action, Shooter, "Souls-like").
- Puntuación simple: coincidencia de género/mood + penalización por tiempo ya jugado + aleatoriedad controlada para no repetir siempre los mismos 3.

**MVP**

- Una vista con input de Steam ID, tres preguntas y tres tarjetas.
- Sin cuentas, sin base de datos de usuarios: caché en Postgres compartida para `appdetails` y `owned_games`.
- Solo géneros y categorías de `appdetails` (sin tags comunitarias).

**Complejidad y riesgos**

- **Media-baja.** El riesgo principal es la calidad de la recomendación con datos pobres (géneros son amplios). Mitigación: mensaje honesto ("sugerencia aproximada") y permitir "otra ronda".
- Rate limit de `appdetails` si el backlog es grande → cachear agresivamente.

---

### 4.2 Idea 4 — "¿Puedo jugarlo?" · Chequeo de hardware en el navegador

**Descripción**

Web donde el usuario, sin instalar nada, ve si su equipo puede mover un juego de Steam. Se detecta la GPU desde el navegador (WebGL) y se compara con los requisitos mínimos y recomendados del juego. Veredicto simple: **Sí / Ajustado / No**, con los requisitos lado a lado.

**Flujo de usuario**

1. La página detecta automáticamente la GPU (y núcleos de CPU, RAM aproximada si es posible) al cargar.
2. El usuario pega la URL o el nombre del juego (o su App ID).
3. Se muestran requisitos mínimos y recomendados extraídos de Steam, junto al hardware detectado.
4. Veredicto con semáforo y explicación breve ("Tu GPU supera el mínimo pero no el recomendado").

**Datos y endpoints necesarios**

- `store.steampowered.com/api/appdetails?appids=<id>` → `pc_requirements.minimum` y `pc_requirements.recommended` (son HTML en texto libre, hay que parsearlos).
- **Detección de GPU:**
  ```js
  canvas.getContext('webgl').getExtension('WEBGL_debug_renderer_info')
  // → UNMASKED_RENDERER_WEBGL
  ```
  Devuelve cadenas tipo `ANGLE (NVIDIA, NVIDIA GeForce GTX 1060 Direct3D11 vs_5_0 ps_5_0, D3D11)`.
- **CPU:** `navigator.hardwareConcurrency` (solo número de núcleos; no se puede detectar el modelo desde el navegador).
- **RAM:** no accesible de forma fiable; `navigator.deviceMemory` (aproximada, solo en algunos navegadores).

**Lógica clave**

- Parsear el HTML de requisitos: extraer pares `clave: valor` de los `<li>` (OS, Processor, Memory, Graphics, Storage).
- Normalizar nombres de GPU: "GTX 1060" ≡ "NVIDIA GeForce GTX 1060". Mantener una tabla/BD de GPUs con puntuación aproximada (p. ej. PassMark o ranking propio) para comparar.
- **Veredicto:**
  - **Sí:** GPU detectada ≥ recomendada y RAM/núcleos suficientes.
  - **Ajustado:** cumple mínimo pero no recomendado, o datos incompletos.
  - **No:** por debajo del mínimo.
- Ser explícito sobre las limitaciones: "No podemos detectar tu CPU exacta; el veredicto se basa en GPU y núcleos".

**MVP**

- Una vista: detección de GPU (`useGPU()` en React) + pegar App ID + tabla comparativa + semáforo.
- Tabla de GPUs con ~200 modelos populares puntuados manualmente o vía dataset público.
- Sin cuentas, sin historial.

**Complejidad y riesgos**

- **Media-alta** por el parseo de HTML libre y la normalización de hardware.
- El veredicto nunca será 100 % fiable; hay que comunicarlo.
- La detección de CPU es prácticamente inexistente → el chequeo realista es GPU + VRAM aproximada + RAM aproximada + núcleos.
- Juegos sin requisitos publicados: mostrar "sin datos" en lugar de fallar.

---

### 4.3 Idea 11 — "¿Qué jugamos todos?" · Selector grupal

**Descripción**

Web donde se introducen los Steam IDs de un grupo de amigos y la app calcula qué juegos tienen **todos en común** y son **multijugador**. Un clic y aparece la lista de candidatos para la noche de juego.

**Flujo de usuario**

1. Pegar 2–6 Steam IDs (o vanity URLs).
2. La app valida que los perfiles son públicos.
3. Muestra la intersección de bibliotecas filtrada por categorías multijugador, ordenada por popularidad o por horas jugadas del grupo.
4. Cada juego enlaza a su página de tienda y a `steam://run/<appid>`.

**Datos y endpoints necesarios**

- `IPlayerService/GetOwnedGames/v0001` por cada Steam ID → `appid`, `name`, `playtime_forever`.
- `store.steampowered.com/api/appdetails?appids=<id>` → `categories` (incluye "Multi-player", "Co-op", "Online Co-op", "Local Co-op", "Shared/Split Screen", "Cross-Platform Multiplayer", "Remote Play Together", etc.).
- `ISteamUser/GetPlayerSummaries/v0002` → nombres y avatares para mostrar el grupo.

**Lógica clave**

- Intersección de `appid` entre todos los perfiles.
- Filtro: `categories` contiene alguna de las categorías multijugador relevantes.
- Orden: por suma de `playtime_forever` del grupo (juegos que ya conocen) o por `metacritic`/reseñas (juegos nuevos) — configurable.
- **Caché obligatoria de `appdetails`:** un grupo con 100 juegos en común implica 100 llamadas; el rate limit ronda las 200 peticiones / 5 min por IP/clave. Sin caché, la experiencia se degrada.

**MVP**

- Input de 3–5 Steam IDs, intersección, filtro multijugador, lista con portada y enlace.
- Caché en Postgres compartida con TTL de 7 días para `appdetails`.
- Sin cuentas, sin persistencia de grupos.

**Complejidad y riesgos**

- **Media.** El riesgo principal es el rate limit de `appdetails` y los perfiles privados (no se puede hacer nada; avisar al usuario).
- La intersección con grupos grandes puede tardar; mostrar progreso ("analizando 120 juegos…").

---

### 4.4 Idea 16 — "Traductor de jerga de Steam" · Glosario colaborativo

**Descripción**

Extensión de navegador que, al pasar el ratón por etiquetas de juegos en la tienda de Steam ("Roguelike", "Metroidvania", "Bullet Hell", "Souls-like", "Walking simulator"…), muestra una definición breve y un ejemplo de juego popular. Ayuda a jugadores nuevos a entender el vocabulario de la comunidad.

**Flujo de usuario**

1. El usuario instala la extensión (Chrome/Firefox, Manifest V3).
2. Navega por la tienda de Steam; al hacer hover sobre una tag, aparece un tooltip con definición + ejemplo.
3. Opcional: botón "ver más" que abre una ficha con definición extendida y 2–3 juegos representativos.

**Datos y endpoints necesarios**

- **No requiere Steam Web API** para el funcionamiento básico: las tags ya están en el DOM de la página de tienda.
- Diccionario de tags: curado a mano (JSON estático empaquetado en la extensión) con `tag → {definición, ejemplo, enlaces}`. Empezar con 30–50 tags frecuentes.
- Fase 2 (opcional): backend colaborativo para sugerir/editar definiciones (requiere moderación).

**Lógica clave**

- Content script que detecta los elementos de tag en la página de tienda (selector CSS estable; Steam cambia el markup con frecuencia → aislar en un módulo).
- Hover → renderizar tooltip con la definición del diccionario.
- Si la tag no está en el diccionario, no mostrar nada (o "sin definición todavía").
- "Colaborativo" en el MVP = diccionario abierto en el repo (PRs), no una plataforma de edición en vivo.

**MVP**

- Extensión Manifest V3 con content script + diccionario JSON de ~30 tags.
- Tooltip estilizado, accesible (teclado) y con enlace al ejemplo.
- Sin backend.

**Complejidad y riesgos**

- **Baja-media.** El riesgo principal es la fragilidad del DOM de Steam (cambios de clases/estructura). Mitigación: selectores tolerantes y tests manuales tras cada cambio relevante.
- La parte "colaborativa" real (backend, moderación, cuentas) es un proyecto en sí; dejarla para fase 2.

---

### 4.5 Idea 17 — "Resumen de parches"

**Descripción**

Aplicación que, para los juegos que el usuario sigue (en su wishlist o en su biblioteca), recoge las notas de parche recientes y las presenta resumidas en 3–4 líneas. El usuario se entera de cambios importantes sin leer muros de texto.

**Flujo de usuario**

1. Introducir Steam ID (perfil público) o elegir juegos manualmente.
2. La app lista los juegos seguidos con las últimas 2–3 notas de parche.
3. Cada nota aparece limpia de HTML y resumida; enlace a la noticia original en Steam.

**Datos y endpoints necesarios**

- `ISteamNews/GetNewsForApp/v0002/?appid=<id>&count=<n>&maxlength=<n>` → JSON con `title`, `contents` (HTML), `date`, `url`.
- Lista de juegos seguidos:
  - **Biblioteca:** `IPlayerService/GetOwnedGames/v0001`.
  - **Wishlist:** no hay endpoint público oficial estable. Opciones: endpoint de tienda `/wishlist/profiles/<steamid>/wishlistdata` (no oficial, requiere perfil público) o pedir al usuario que pegue App IDs manualmente en el MVP.

**Lógica clave**

- Limpiar HTML de `contents` (strip tags, normalizar espacios).
- **Resumen sin LLM (MVP):** heurística → título + fecha + primer párrafo + bullets detectados (`<li>`), truncado a ~3–4 líneas. Marcar claramente "resumen automático".
- **Resumen con LLM (fase 2):** enviar el texto limpio a un modelo y pedir un resumen de 3–4 líneas. Añade coste y gestión de API key; hacerlo opcional.
- Filtrar por fecha (últimos 30 días) y por juego.

**MVP**

- Input de Steam ID (biblioteca) o lista manual de App IDs.
- `GetNewsForApp` por juego, limpieza de HTML, resumen heurístico, lista con enlaces.
- Sin LLM, sin cuentas.

**Complejidad y riesgos**

- **Baja-media.** `GetNewsForApp` es un endpoint limpio y estable.
- El riesgo está en la calidad del resumen heurístico (puede ser pobre) y en la wishlist (endpoint no oficial). Mitigación: empezar con biblioteca + App IDs manuales; añadir wishlist después.
- Rate limit: `GetNewsForApp` es más permisivo que `appdetails`, pero cachear igualmente (TTL 1–6 h).

---

## 5. Infraestructura técnica compartida

### 5.1 Steam Web API — conceptos básicos

- **API key:** se obtiene en <https://steamcommunity.com/dev/apikey>. Es gratuita y personal.
- **Límite global:** ~100.000 llamadas/día por clave.
- **Rate limit práctico de `appdetails`:** ~200 peticiones / 5 minutos. Es el cuello de botella real de las ideas 1 y 11.
- **Perfiles privados:** `GetOwnedGames` devuelve vacío o error. Hay que detectarlo y avisar al usuario, no fallar en silencio.
- **Atribución:** los términos de la Steam Web API piden atribución; incluir un aviso en el pie ("Datos de Steam").

### 5.2 Endpoints relevantes por idea

| Endpoint | Idea 1 | Idea 4 | Idea 11 | Idea 16 | Idea 17 |
|---|:---:|:---:|:---:|:---:|:---:|
| `IPlayerService/GetOwnedGames` | ✅ | — | ✅ | — | ✅ |
| `ISteamUser/GetPlayerSummaries` | opcional | — | ✅ | — | opcional |
| `store.steampowered.com/api/appdetails` | ✅ | ✅ | ✅ | — | — |
| `ISteamNews/GetNewsForApp` | — | — | — | — | ✅ |
| Wishlist (no oficial) | — | — | — | — | fase 2 |
| Detección WebGL (navegador) | — | ✅ | — | — | — |
| DOM de tienda (extensión) | — | — | — | ✅ | — |

### 5.3 Caché compartida

Postgres gestionado externo con tablas:

| Tabla | Clave | Contenido | TTL |
|---|---|---|---|
| `appdetails_cache` | `appid` (PK) | `payload` JSONB, `fetched_at` | 7 días |
| `news_cache` | `appid`, `fetched_at` | `payload` JSONB | 1–6 h |
| `owned_games_cache` | `steamid` (PK) | `payload` JSONB, `fetched_at` | 1 h |

Además, un **throttler** de peticiones a `appdetails` (cola con límite de 200/5 min) para las ideas 1 y 11.

### 5.4 Consideraciones legales y de atribución

- Incluir aviso de que los datos provienen de la Steam Web API.
- No almacenar datos personales más allá de lo necesario (Steam ID público y caché de catálogo).
- Respetar los términos de uso de Steam y de cualquier dataset de GPUs que se use.

---

## 6. Comparativa y priorización

| Idea | Dificultad | Riesgo principal | Valor para el usuario | Potencial de difusión | MVP estimado |
|---|---|---|---|---|---|
| **1.** ¿A qué juego? | Media-baja | Calidad de la recomendación con datos pobres (tags comunitarias no disponibles en `appdetails`) | Alto (resuelve parálisis de backlog) | Medio | 1–2 semanas |
| **4.** ¿Puedo jugarlo? | Media-alta | Parseo de requisitos en HTML libre + normalización de GPUs; CPU no detectable | Alto (evita compras malas) | Alto (muy compartible) | 2–3 semanas |
| **11.** ¿Qué jugamos todos? | Media | Rate limit de `appdetails`; perfiles privados | Alto en grupo (boca a boca) | Alto | 1–2 semanas |
| **16.** Traductor de jerga | Baja-media | Fragilidad del DOM de Steam | Medio (nicho: nuevos jugadores) | Medio | 3–5 días |
| **17.** Resumen de parches | Baja-media | Calidad del resumen heurístico; wishlist no oficial | Medio-alto (ahorra tiempo) | Medio | 3–7 días |

---

## 7. Orden recomendado de implementación

Se recomienda empezar por **una sola idea**, hacer un MVP enseñable y dejar las demás en el cajón. El orden propuesto:

1. **Idea 17 — Resumen de parches.**
   - Endpoint más limpio (`GetNewsForApp`), sin dependencia de perfiles de amigos ni de parseo de HTML de requisitos.
   - Permite tener algo funcionando en un fin de semana.
   - El resumen se empieza con heurísticas y se mejora después (LLM opcional).
   - Aporta la caché y el backend que reutilizarán las demás.
2. **Idea 11 — ¿Qué jugamos todos?**
   - El valor está en el uso en grupo (boca a boca).
   - Reutiliza la caché de `appdetails` que ya se montó en la idea 17.
   - Requiere montar el throttler de `appdetails` desde el principio.
3. **Idea 1 — ¿A qué juego?**
   - Reutiliza `GetOwnedGames` y `appdetails` de la idea 11.
   - El reto es la lógica de recomendación; se puede iterar sin tocar infraestructura.
4. **Idea 16 — Traductor de jerga.**
   - Proyecto independiente (extensión), de bajo coste.
   - Buen candidato para intercalar como "descanso" entre ideas grandes.
   - El diccionario se puede ir ampliando con PRs de la comunidad.
5. **Idea 4 — ¿Puedo jugarlo?**
   - La más vistosa de demo, pero también la que más fontanería tiene (parseo HTML, normalización de hardware, veredicto heurístico).
   - Dejarla para cuando se tenga experiencia con la API y con el manejo de datos sucios.

> **Nota:** si el objetivo es tener algo publicable cuanto antes, el orden **17 → 16 → 11 → 1 → 4** también es válido (empezar por las dos más ligeras). Si el objetivo es aprender la API a fondo, el orden **17 → 11 → 1 → 4 → 16** concentra el grueso técnico al principio.

---

## 8. Decisión tecnológica

### 8.1 Backend

| Aspecto | Decisión |
|---|---|
| Lenguaje / runtime | **Java 21 LTS** (bytecode y runtime). En local se compila con el JDK 24 instalado usando `options.release = 21` |
| Framework | **Spring Boot 4.2.1** (última estable de Initializr; ver [§8.3](#83-compatibilidad-de-la-steam-web-api-con-el-stack)) |
| JSON / Jackson | **Jackson 3**, incluido en Boot 4: `JsonNode` y `ObjectMapper` están en `tools.jackson.databind.*` (las anotaciones siguen en `com.fasterxml.jackson.annotation.*`) |
| IDE | IntelliJ IDEA |
| Build | **Gradle** (recomendado por arranque más rápido; Maven también válido) |
| Cliente HTTP | **RestClient** (Spring 6.1+); virtual threads de Java 21 para fan-out (idea 11) |
| Parseo HTML (idea 4) | **Jsoup** |
| Caché en proceso | **Caffeine** (`@Cacheable`) |
| Caché persistente | **Postgres** externo vía `JdbcTemplate` (ver [§10](#10-base-de-datos-caché)) |
| Throttler de `appdetails` | **Bucket4j** o `Semaphore` + `@Scheduled` |
| OpenAPI | **springdoc-openapi** para generar tipos TS en el frontend |
| Tests | **JUnit 5 + MockMvc + WireMock** para la Steam API |

### 8.2 Frontend

| Aspecto | Decisión |
|---|---|
| Framework | **React 19 + Vite 8 + TypeScript 7** |
| IDE | VS Code |
| Estado de servidor | **TanStack Query 5** (React Query) |
| Cliente HTTP | `fetch` tipado (`src/api/client.ts`); tipos generados desde OpenAPI (`openapi-typescript`) en Fase 4 |
| Estilos | **Tailwind CSS 4** (plugin `@tailwindcss/vite`) |
| Lint | **oxlint** (plantilla de Vite 8) |
| Renderizado | Sin SSR: **SPA estática** |

### 8.3 Compatibilidad de la Steam Web API con el stack

> Investigación de compatibilidad entre la Steam Web API y el stack elegido (Java 21 + Spring Boot / React + Vite / Render + Vercel). Es la sección de referencia obligada antes de escribir cualquier integración.

#### 8.3.1 Conclusión adelantada

- La compatibilidad es **alta en el backend Java** y **problemática si el frontend React intenta llamar a Steam directamente**.
- La arquitectura ya definida (**React → Spring Boot → Steam**) **no es solo una buena práctica: es obligatoria**. Hay dos motivos independientes:
  1. **CORS:** la Steam Web API no envía cabeceras CORS, así que el navegador bloquea las peticiones.
  2. **Seguridad:** la `STEAM_API_KEY` viaja como *query parameter*; si el navegador llamara a Steam, la clave quedaría expuesta en el bundle y en el historial de red del usuario.
- Hay que asumir dos realidades técnicas:
  - **Rate limit estricto** en `appdetails` (~200 req / 5 min por IP).
  - **JSON con clave dinámica** en ese mismo endpoint (la clave superior es el App ID).

```
┌─────────────────┐    HTTPS/JSON     ┌──────────────────┐     key=...     ┌─────────────────┐
│  React + Vite   │ ────────────────► │  Spring Boot     │ ──────────────► │  Steam Web API  │
│  (Vercel CDN)   │ ◄──────────────── │  (Render)        │ ◄────────────── │                 │
└─────────────────┘   /api/v1/...     └──────────────────┘     JSON        └─────────────────┘
  sin STEAM_API_KEY                      Caffeine + Postgres + Bucket4j
```

**Regla de oro:** React **nunca** llama a `api.steampowered.com` ni a `store.steampowered.com`. El backend es el único cliente de Steam.

#### 8.3.2 Backend Java 21 + Spring Boot: compatibilidad alta

Existen precedentes reales en producción:

- Proyecto con **Java 17 + Spring Boot 3.5.0 + Maven + Jackson** que consume la Steam Web API.
- **Steam Price Checker** con Spring Boot 3.5.6 + Java 21 que consulta el mercado de Steam.
- Varios proyectos con **Spring Boot + `RestClient`** para `GetOwnedGames` y `GetPlayerSummaries`.
- Un **MCP server** en Java 25 + Spring Boot 4.1 que usa la Steam Web API.

**Forma de llamada:** la API key se pasa como *query parameter* (`key=` o `api_key=`) en peticiones GET/POST. La clave se vincula a un dominio o a cualquier IP en aplicaciones de backend. Encaja con `RestClient` + `@Value("${app.steam.api-key}")` o `@ConfigurationProperties`.

**Librerías Java disponibles (opcionales):**

| Librería | Notas |
|---|---|
| `com.lukaspradel:steam-web-api` | Wrapper Java de la Steam API; la opción más madura |
| `com.ibasco.agql:agql-steam-webapi` | Implementación de interfaces Steam Web API, mantenida |
| `Aquerr/steam-web-api-client` | Cliente simple en Java 17 + Jackson |
| `lpradel/steam-web-api-java` | Librería Java para datos de la Steam API |
| `JavaSteam` (longi94) | Interactúa directamente con servidores de Valve; más pesada, no necesaria |

> **Recomendación:** para las cinco ideas, **`RestClient` + Jackson + `JsonNode`** es suficiente. Las librerías añaden una dependencia que no compensa para endpoints tan simples. Si se quiere reducir boilerplate, `com.lukaspradel:steam-web-api` es la opción más madura.

**Punto crítico de Jackson:** `appdetails` devuelve un JSON cuya clave superior es el App ID (dinámica), no una estructura fija:

```json
{
  "730": {
    "success": true,
    "data": { "type": "game", "name": "Counter-Strike 2", "...": "..." }
  }
}
```

No se puede mapear directamente a un POJO con un campo fijo. Hay que usar `Map<String, JsonNode>` (o `JsonNode`) y leer `data` **después** de comprobar `success`:

```java
Map<String, JsonNode> response = restClient.get()...retrieve().body(new ParameterizedTypeReference<>() {});
JsonNode entry = response.get(String.valueOf(appId));
if (entry == null || !entry.path("success").asBoolean(false)) {
    return Optional.empty(); // app retirada, bloqueada por región o rate-limited
}
JsonNode data = entry.path("data");
```

Esto es compatible con Jackson sin problema, pero **hay que diseñarlo así desde el principio**. Con Spring Boot 4 (Jackson 3) los imports son `tools.jackson.databind.JsonNode` y `tools.jackson.databind.ObjectMapper`. En Boot 4 el starter web se llama `spring-boot-starter-webmvc` (no `spring-boot-starter-web`).

**`GetOwnedGames`:** funciona con `RestClient`; hay que pasar `include_appinfo=1` para obtener nombres de juegos y comprobar si la respuesta viene vacía (perfil privado).

#### 8.3.3 Frontend React + Vite: no puede llamar a Steam directamente

- La Steam Web API **no soporta CORS**. Las peticiones desde el navegador (React, `fetch`, Axios) serán bloqueadas por la política de mismo origen. No hay JSONP que lo resuelva.
- **Consecuencia directa:** React debe llamar al backend Spring Boot, y el backend es el único que habla con Steam. La arquitectura `React → /api/v1/... → Spring Boot → Steam` queda **confirmada como obligatoria**, no opcional.

Implicaciones:

- El frontend **no necesita** la `STEAM_API_KEY`; esa clave vive solo en Render.
- El **proxy de Vite** en desarrollo (`/api → http://localhost:8080`) y **`CORS_ALLOWED_ORIGINS`** en producción siguen siendo necesarios, pero ahora el CORS es **entre Vercel y Render**, no entre React y Steam.
- En el frontend no debe existir ninguna variable `VITE_STEAM_*`.
- Opcional: `Content-Security-Policy` con `connect-src 'self' https://tu-backend.onrender.com` para hacer imposible, por accidente, llamar a `api.steampowered.com`.

#### 8.3.4 Rate limits: el backend Java debe cachear y limitar

Límites prácticos documentados por la comunidad:

| Endpoint | Límite práctico | Implicación |
|---|---|---|
| `appdetails` | ~200 peticiones / 5 min por IP antes de *soft throttling* (`success: false`) | Ideas 1 y 11 necesitan caché en Postgres + throttler |
| `GetPlayerSummaries` | ~25 req/s con *burst lock* (endurecido en 2025) | No es cuello de botella para grupos pequeños |
| Review API | ~50 req/min | No se usa en las cinco ideas |

**Matiz importante para Render:** el límite de `appdetails` es **por IP**. En Render, el backend comparte IP de salida con otros servicios; si la instancia escala o hay más tráfico, el límite se consume antes. La caché en Postgres compartida **no es solo una optimización: es la defensa principal contra el rate limit**.

**Schema drift:** hay reportes de que los campos de `appdetails` cambian silenciosamente. El código Java debe ser tolerante (leer campos opcionales, no fallar si falta uno) y tener tests con fixtures reales.

**Normalización de parámetros para la caché:** `appdetails` acepta `cc` (país) y `l` (idioma). Si dos usuarios consultan con distinta configuración regional, no pueden compartir entrada de caché. Para el MVP se usa **siempre** `filters=basic&cc=US&l=english`, de modo que la clave de caché sea solo `appid`.

**Fuga de secretos en logs:** como la key viaja en la *query string*, activar `logging.level.org.springframework.web.client=DEBUG` volcaría la URL completa con `key=...` en los logs de Render. Mantener ese logger en `INFO` y no loguear nunca la URL de salida con parámetros.

#### 8.3.5 Compatibilidad endpoint por endpoint con las ideas

| Endpoint | Idea | Compatibilidad con Java / Spring Boot | Notas |
|---|---|---|---|
| `IPlayerService/GetOwnedGames` | 1, 11, 17 | ✅ Alta | `RestClient` + `include_appinfo=1`; comprobar perfil público |
| `store.steampowered.com/api/appdetails` | 1, 4, 11 | ✅ Alta, con matices | JSON con clave dinámica → `JsonNode`; rate limit 200/5 min; schema drift |
| `ISteamUser/GetPlayerSummaries` | 11 | ✅ Alta | Límite ~25 req/s |
| `ISteamNews/GetNewsForApp` | 17 | ✅ Alta | Endpoint limpio; cachear con TTL 1–6 h; no requiere key |
| Wishlist (no oficial) | 17 | ⚠️ Media | Endpoint de tienda no oficial; en MVP usar biblioteca + App IDs manuales |
| Detección WebGL | 4 | ✅ En React | Hook `useGPU()`; el backend Java recibe la cadena y compara |
| DOM de tienda | 16 | ✅ En extensión TS | No afecta al backend Java; Steam cambia el markup → aislar selectores |

#### 8.3.6 Términos de uso y atribución

La Steam Web API tiene **Terms of Use** propios; la licencia para usar la API y los datos de Steam está sujeta a restricciones, incluida la prohibición de usos que violen el Steam Subscriber Agreement. Para un proyecto personal no comercial no hay problema, pero conviene:

- Incluir un aviso de atribución ("Datos de Steam") en el pie de la web.
- No revender los datos.

#### 8.3.7 Riesgos específicos del stack y mitigaciones

| Riesgo | Impacto | Mitigación |
|---|---|---|
| React llama a Steam directamente | Bloqueado por CORS | Backend Spring Boot como único cliente de Steam; proxy en Vite en dev |
| `appdetails` supera 200 req/5 min | Respuestas `success: false` | Caché Postgres + Bucket4j / Semaphore throttler |
| JSON de `appdetails` con clave dinámica | Error de deserialización | `Map<String, JsonNode>` / `JsonNode`, no POJO con campo fijo |
| Perfil privado | `GetOwnedGames` vacío | Detectar y mostrar mensaje claro |
| Schema drift en `appdetails` | Campos que desaparecen | Lectura tolerante + tests con fixtures |
| Rate limit por IP en Render | Compartida con otros servicios | Caché agresiva; evitar llamadas redundantes |
| Cold start de Render | Primera petición lenta | Aceptar en MVP; ping externo opcional |
| API key en logs | Filtración de secreto | Logger HTTP en `INFO`; nunca loguear query params |

#### 8.3.8 Reglas de implementación derivadas

- [ ] `React` solo conoce `VITE_API_BASE_URL`; ninguna variable con la clave de Steam.
- [ ] El backend es el único que importa `RestClient` contra Steam.
- [ ] `appdetails` se parsea con `Map<String, JsonNode>` y se comprueba `success` antes de leer `data`.
- [ ] `appdetails` siempre con `filters=basic&cc=US&l=english` para compartir caché.
- [ ] Caché en Postgres obligatoria para `appdetails` (ideas 1 y 11) + Caffeine delante.
- [ ] Throttler Bucket4j en el método `getAppDetails`, no en todo el cliente.
- [ ] Tests con fixtures reales de WireMock para: `success: true`, `success: false` y campo faltante.
- [ ] Aviso "Datos de Steam" en el pie.
- [ ] `CORS_ALLOWED_ORIGINS` con el dominio exacto de Vercel.

---

## 9. Arquitectura

**Enfoque:** *package-by-feature* con capas pragmáticas. Sin hexagonal/DDD formal; una interfaz para `SteamClient` es suficiente. Las capas reales son tres: **web → service → integración/caché**.

### 9.1 Estructura del repositorio

```
AppSteam/
├── CONTEXTO.md
├── .gitignore
├── backend/          # Spring Boot (Gradle wrapper incluido)
└── frontend/         # React + Vite + TypeScript
```

### 9.2 Backend (Spring Boot)

```
backend/
└── src/main/java/com/tuapp/
    ├── config/                  # @Configuration, RestClient, Caffeine, CORS, properties
    ├── shared/
    │   ├── steam/               # integración con Steam
    │   │   ├── SteamClient.java          (interfaz)
    │   │   ├── HttpSteamClient.java      (RestClient + throttler)
    │   │   ├── SteamThrottler.java       (200 req / 5 min)
    │   │   └── dto/                      (records de la API)
    │   ├── cache/               # AppDetailsCache, NewsCache, OwnedGamesCache (Postgres)
    │   └── web/                 # @RestControllerAdvice, errores, atribución
    ├── backlog/                 # idea 1
    │   ├── BacklogController.java        (@RestController, JSON)
    │   ├── BacklogService.java           (lógica de recomendación)
    │   └── BacklogModels.java
    ├── group/                   # idea 11
    │   ├── GroupController.java
    │   ├── GroupService.java
    │   └── GroupModels.java
    ├── patchnews/               # idea 17
    │   ├── PatchNewsController.java
    │   ├── PatchNewsService.java
    │   └── PatchNewsModels.java
    └── hardware/                # idea 4 (parseo requisitos + tabla GPUs)
        ├── HardwareController.java
        ├── HardwareService.java
        └── GpuTable.java
```

**Reglas de dependencia**

- `Controller → Service → (SteamClient / Cache)`. Nunca al revés.
- `Service` no conoce HTTP ni SQL; solo interfaces.
- `HttpSteamClient` es el único que habla con `RestClient` y con el throttler.
- La caché es colaborador del servicio, no un detalle enterrado dentro del cliente HTTP.
- Sin mappers DTO↔entidad↔dominio en el MVP: records de Java como modelo de respuesta y como modelo interno.

### 9.3 Frontend (React)

```
frontend/
├── src/
│   ├── api/                     # cliente generado desde OpenAPI
│   ├── features/
│   │   ├── backlog/
│   │   ├── group/
│   │   ├── patchnews/
│   │   └── hardware/            # incluye hook useGPU() con WebGL
│   ├── components/
│   └── main.tsx
├── vite.config.ts               # proxy /api → backend en dev
└── package.json
```

### 9.4 Endpoints REST (v1)

| Método | Ruta | Descripción |
|---|---|---|
| `GET` | `/api/v1/backlog/pick?steamId=&time=&mood=` | Idea 1: 3 recomendaciones del backlog |
| `GET` | `/api/v1/group/common?steamIds=a,b,c` | Idea 11: intersección multijugador |
| `GET` | `/api/v1/patches?steamId=` o `?appIds=` | Idea 17: notas de parche resumidas |
| `GET` | `/api/v1/hardware/check?appId=&gpu=` | Idea 4: la GPU la detecta el frontend |
| `GET` | `/api/v1/glossary` | Fase 2, para la extensión (idea 16) |

### 9.5 Por qué capas pragmáticas y no hexagonal/DDD

- Hay una dependencia externa sucia y compartida (Steam Web API) que conviene aislar tras una interfaz → testabilidad con WireMock.
- Tres features reutilizan la misma infraestructura (cliente, caché, throttler) → sin capas se duplican llamadas.
- No hay dominio rico, ni múltiples adaptadores reales, ni equipos → hexagonal/DDD sería más código de infraestructura que de producto.

---

## 10. Base de datos (caché)

No es requisito funcional de las ideas, sí de la fiabilidad con la Steam Web API. En Render el contenedor es efímero; en Vercel el frontend no necesita BD.

**Esquema mínimo (Postgres):**

```sql
CREATE TABLE appdetails_cache (
  appid      BIGINT PRIMARY KEY,
  payload    JSONB NOT NULL,
  fetched_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE news_cache (
  appid      BIGINT NOT NULL,
  fetched_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  payload    JSONB NOT NULL,
  PRIMARY KEY (appid, fetched_at)
);

CREATE TABLE owned_games_cache (
  steamid    BIGINT PRIMARY KEY,
  payload    JSONB NOT NULL,
  fetched_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
```

**TTL:** `appdetails` 7 días, `news` 1–6 h, `owned_games` 1 h. La expiración se gestiona en la consulta:

```sql
WHERE fetched_at > now() - interval '7 days'
```

**Proveedor recomendado:** **Neon** (Postgres gratuito, sin expiración) o **Supabase**. Prisma Postgres también sirve. **Evitar la Postgres gratuita de Render** (expira a los 30 días).

**Conexión:** `DATABASE_URL` como variable de entorno en Render.

---

## 11. Despliegue

### 11.1 Frontend en Vercel

- Framework preset: **Vite**. Build: `npm run build`. Output: `dist/`.
- Variable de entorno: `VITE_API_BASE_URL=https://tu-backend.onrender.com`.
- Dominio: `tu-app.vercel.app` (o custom).
- Sin hibernación; CDN global.

### 11.2 Backend en Render

- Tipo: **Web Service**. Runtime: **Docker** (recomendado) o Java buildpack.
- `Dockerfile` con `eclipse-temurin:21-jre` + JAR; escuchar en `PORT` (Render lo inyecta).
- Variables de entorno: `STEAM_API_KEY`, `DATABASE_URL`, `CORS_ALLOWED_ORIGINS=https://tu-app.vercel.app`.
- JVM ajustada: `-XX:MaxRAMPercentage=75` (el plan gratuito da 512 MB).
- Asumir hibernación tras 15 min → *cold start* de ~30–60 s en la primera petición. Mitigación opcional: un cron externo (p. ej. cron-job.org) que haga ping cada 10 min; o aceptar la espera en el MVP.
- Sin disco persistente: toda persistencia va a Postgres externo.

### 11.3 CORS

- En Spring Boot: `@CrossOrigin` o `WebMvcConfigurer` con `allowedOrigins` leyendo `CORS_ALLOWED_ORIGINS`.
- En dev: proxy de Vite (`/api → http://localhost:8080`) para no pelearse con CORS en local.

### 11.4 Extensión (idea 16)

- Publicación en Chrome Web Store / Firefox Add-ons.
- Sin backend en MVP. Si en fase 2 necesita backend, consume `GET /api/v1/glossary` del mismo Spring Boot.

---

## 12. Flujo de desarrollo local

| Proyecto | Herramienta | Comando | Puerto |
|---|---|---|---|
| Backend | IntelliJ IDEA | `./gradlew bootRun` | `:8080` |
| Frontend | VS Code | `npm run dev` | `:5173` |
| Extensión | VS Code | `npm run build` + "Load unpacked" | — |

- `STEAM_API_KEY` y `DATABASE_URL` en `application-local.yml` (**no versionado**).
- **BD local:** opcional; para el MVP se puede usar H2 en memoria en local y Neon en producción, con el mismo esquema.

---

## 13. Riesgos y consideraciones transversales

- **Rate limits:** `appdetails` es el endpoint crítico. Sin caché y throttling, las ideas 1 y 11 se rompen con bibliotecas grandes.
- **Perfiles privados:** `GetOwnedGames` falla o devuelve vacío. Detectar y mostrar mensaje claro ("tu perfil debe ser público").
- **Tags comunitarias:** no están en `appdetails`. Para las ideas 1 y 16 hay que asumir scraping, API no oficial o diccionario propio. Documentar la decisión.
- **Wishlist:** no hay endpoint público oficial estable. En el MVP de la idea 17, usar biblioteca + App IDs manuales.
- **DOM de Steam:** cambia con frecuencia; la extensión (idea 16) debe aislar los selectores en un módulo y tener tests manuales tras cambios.
- **Requisitos de hardware en HTML libre:** el parseo (idea 4) es frágil; asumir que algunos juegos no tendrán datos y mostrar "sin datos".
- **Detección de CPU desde el navegador:** imposible obtener el modelo. El veredicto de la idea 4 se basa en GPU + núcleos + RAM aproximada.
- **Atribución y términos:** incluir aviso de datos de Steam y respetar los términos de la API.
- **Sin cuentas en el MVP:** todo se basa en Steam ID público; si se añade persistencia, hacerlo con consentimiento y mínimo dato.
- **Cold start de Render:** la primera petición tras 15 min de inactividad tarda 30–60 s. Calentar antes de demos en vivo o usar ping externo.
- **Memoria de 512 MB en Render:** Spring Boot + Jackson + Jsoup + Caffeine cabe, pero la caché pesada va a Postgres, no a memoria.
- **CORS entre dominios:** Vercel (`*.vercel.app`) y Render (`*.onrender.com`) son orígenes distintos; configurar `CORS_ALLOWED_ORIGINS` con el dominio exacto de Vercel (y el de preview si se usa).
- **Secretos:** `STEAM_API_KEY` y `DATABASE_URL` solo en variables de entorno de Render (y en `application-local.yml` no versionado). Nunca en el repo.

> Ver también [§8.3.7](#837-riesgos-específicos-del-stack-y-mitigaciones) para los riesgos específicos del stack.

---

## 14. Próximos pasos

1. Obtener la API key en <https://steamcommunity.com/dev/apikey> y probar `GetOwnedGames` con un perfil público propio.
2. Elegir la primera idea (recomendado: **idea 17**) y definir su MVP concreto: pantallas, endpoints, estructura de datos.
3. Montar el esqueleto técnico:
   - backend Spring Boot + caché Postgres + throttler de `appdetails`;
   - frontend React + Vite con proxy;
   - `Dockerfile` para Render;
   - proyecto Vercel.
4. Implementar el MVP de la idea elegida y validarlo con 2–3 usuarios reales.
5. Iterar según feedback y, solo entonces, pasar a la siguiente idea reutilizando la infraestructura.

---

## Anexo A — Catálogo completo de ideas (40)

### Tanda 1 (20 ideas)

1. **"¿A qué juego?" – Selector inteligente de backlog** *(seleccionada)* — Web que conecta tu perfil y, con 2–3 preguntas, sugiere 3 juegos de tu backlog.
2. **"Cazador de logros" – Planificador de trofeos** — Ordena tus juegos por cercanía al 100 % de logros.
3. **"Diario de juego" – Registro automático de sesiones** — App de escritorio que detecta el juego en ejecución y registra duración de sesiones.
4. **"Comparador de bibliotecas"** — Calcula % de juegos en común y géneros compartidos entre dos perfiles.
5. **"Radar de deseados" – Alerta de rebajas personalizada** — Bot/extensión que avisa cuando un deseado baja de tu precio objetivo.
6. **"Cronista de precios"** — Gráfico de historial de precios de un juego en el último año.
7. **"Cuenta atrás de lanzamientos"** — Sincroniza tu wishlist y genera un calendario ICS con fechas de lanzamiento.
8. **"Detector de reseñas sospechosas"** — Detecta picos anómalos de reseñas negativas (review-bombing).
9. **"Resumen de reseñas para desarrolladores"** — Extrae los 5 temas más mencionados en las reseñas de un juego.
10. **"Generador de tarjetas de logros"** — Genera una imagen compartible con tus logros y tiempo jugado.
11. **"Página de tienda en 5 minutos"** — Borrador visual de tu página de tienda de Steamworks con checklist de imágenes.
12. **"Simulador de precio"** — Sugiere rango de precio para tu juego indie según la competencia.
13. **"Rastreador de visibilidad"** — Panel con evolución de reseñas y posición en listas de ventas de tu juego.
14. **"Buscador de compañeros de juego"** — Matchmaking por gustos y juegos multijugador en común.
15. **"Torneo exprés"** — Organizador de mini-torneos de un día para juegos con servidores dedicados.
16. **"Traductor de jerga de Steam" – Glosario colaborativo** *(seleccionada)* — Extensión que explica tags como "Roguelike" o "Metroidvania" al pasar el ratón.
17. **"Modo enfoque" – Bloqueador de distracciones** — Silencia notificaciones y bloquea redes sociales durante sesiones de juego "serias".
18. **"Steam Replay extendido"** — Genera tu propio "Wrapped" anual con métricas personalizadas.
19. **"Recordatorio de juegos olvidados"** — Aviso semanal con un juego que no tocas desde hace más de un año.
20. **"Generador de retos aleatorios"** — Propone retos aleatorios para rejugar un juego de tu biblioteca.

### Tanda 2 (20 ideas)

1. **"Steam Sale Bingo"** — Cartón de bingo aleatorio para las rebajas.
2. **"Detector de juegos descatalogados"** — Marca juegos de tu biblioteca que ya no se pueden comprar en Steam.
3. **"Agrupador por franquicia"** — Agrupa tu biblioteca por sagas y muestra cuánto te falta para completarlas.
4. **"¿Puedo jugarlo?" – Chequeo de hardware en el navegador** *(seleccionada)* — Detecta tu GPU vía WebGL y compara con los requisitos del juego.
5. **"Steam Deck Check"** — Dice qué juegos de tu biblioteca están verificados/jugables en Steam Deck (cruce con ProtonDB).
6. **"Calculadora de valor"** — Precio por hora jugada de cada juego de tu biblioteca.
7. **"Cazador de demos"** — Avisa de juegos de tu wishlist con demo, playtest o prueba gratuita disponible.
8. **"Alerta de salida de Early Access"** — Avisa cuando un juego de tu wishlist/biblioteca abandona (o entra en) acceso anticipado.
9. **"Alerta de juegos gratis para reclamar"** — Bot que notifica juegos gratis para siempre en Steam.
10. **"Filtro de biblioteca por características"** — Filtra tu biblioteca por mando, crossplay, Workshop, co-op local, etc.
11. **"¿Qué jugamos todos?" – Selector grupal** *(seleccionada)* — Intersección de bibliotecas de amigos filtrada por multijugador.
12. **"Couch co-op finder"** — Filtra tu biblioteca por cooperativo local / pantalla dividida.
13. **"Buscador de juegos para jugar en pareja"** — Filtro curado de juegos cortos y cooperativos para dos.
14. **"Traductor de reseñas de Steam"** — Resume y explica reseñas en inglés o jerga.
15. **"Plantilla guiada para escribir reseñas"** — Te hace 5 preguntas y genera un borrador de reseña.
16. **"Curador de joyas ocultas"** — Destaca juegos de tu biblioteca con alto % de reseñas positivas pero pocas reseñas.
17. **"Resumen de parches"** *(seleccionada)* — Recoge notas de parche recientes de tus juegos seguidos y las resume en 3–4 líneas.
18. **"Pokédex de logros raros"** — Vitrina de los logros más raros que has conseguido en toda tu biblioteca.
19. **"Mapa de calor de tu biblioteca"** — Visualización de tu biblioteca por género y año de lanzamiento.
20. **"¿Cuánto falta para terminar mi biblioteca?"** — Calcula las horas totales estimadas para completar todo tu backlog.
