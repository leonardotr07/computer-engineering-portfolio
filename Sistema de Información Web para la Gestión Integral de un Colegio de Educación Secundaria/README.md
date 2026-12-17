# EduCoders — Sistema de Información Web para la Gestión Integral de un Colegio de Educación Secundaria

Proyecto desarrollado en el curso de **Ingeniería de Software — Grupo 3**. Consiste en una aplicación web full stack que digitaliza y centraliza la gestión académica, administrativa y financiera de un colegio de educación secundaria.

**Aplicación desplegada (frontend):** <https://proyecto-ingesoft-g3-olive.vercel.app/iniciar-sesion>

**Repositorio BackEnd:** <https://github.com/MatyMaldo/Backend-Ingesoft---G3>

**Repositorio FrontEnd:** <https://github.com/MatyMaldo/Proyecto-Ingesoft---G3>

---

## Tabla de contenido

- [Descripción general](#descripción-general)
- [Roles del sistema](#roles-del-sistema)
- [Módulos y funcionalidades](#módulos-y-funcionalidades)
- [Arquitectura](#arquitectura)
- [API REST](#api-rest)
- [Base de datos](#base-de-datos)
- [Stack tecnológico](#stack-tecnológico)
- [Estructura del proyecto](#estructura-del-proyecto)
- [Puesta en marcha local](#puesta-en-marcha-local)
- [Pruebas](#pruebas)
- [Despliegue](#despliegue)
- [Documentación y recursos](#documentación-y-recursos)
- [Equipo](#equipo)

---

## Descripción general

EduCoders integra en un solo sistema los procesos clave de una institución educativa:

- **Matrícula y pagos:** registro de matrículas por periodo, compromisos de pago de matrícula y pensiones, validación/rechazo de pagos y devoluciones.
- **Evaluación:** cursos, competencias, evaluaciones, notas y libretas parciales de notas en PDF.
- **Asistencia:** control diario de estudiantes y docentes, historial y reportes de inasistencias.
- **Horarios:** matriz semanal de bloques, aulas y sesiones de clase, con validación de cruces.
- **Administración:** gestión de usuarios por rol, año escolar, auditoría de acciones y registro de errores.

La aplicación está separada en dos proyectos:

| Parte | Ubicación | Tecnología |
| :--- | :--- | :--- |
| Backend (API REST) | [`Back/Backend-Ingesoft---G3/backend`](Back/Backend-Ingesoft---G3/backend) | Spring Boot 3.3.5 · Java 17 · MySQL |
| Frontend (SPA) | [`Front/Proyecto-Ingesoft---G3/frontend`](Front/Proyecto-Ingesoft---G3/frontend) | React 18 · Vite 8 · React Router 7 |

---

## Roles del sistema

| Rol | Acceso principal | Pantalla de inicio |
| :--- | :--- | :--- |
| **Administrador** | Usuarios, matrículas, cursos, año escolar, pagos, horarios, auditorías y logs de error | `/administracion/auditorias` |
| **Docente** | Evaluaciones, libretas de notas, asistencia y consulta de horarios | `/evaluaciones` |
| **Estudiante** | Libretas de notas, rendimiento académico, asistencia, cursos y consulta de horarios | `/libreta-notas` |
| **Apoderado** | Libretas y notas de sus estudiantes, rendimiento, asistencia, pagos y horarios | `/cursos` |

La sesión se guarda en `sessionStorage` con un **JWT**. La autorización efectiva se valida en el backend por rol y por endpoint; las restricciones del frontend son solo de interfaz.

---

## Módulos y funcionalidades

### Seguridad y gestión de usuarios (`Seguridad_Auditoria`)
- Inicio de sesión con JWT y cierre de sesión.
- Recuperación de contraseña mediante código enviado por correo (con expiración, cooldown y máximo de intentos).
- Gestión de usuarios: crear, editar, activar/desactivar y filtrar.
- Perfiles especializados con herencia `JOIN`: administradores, docentes, estudiantes y apoderados.
- Carga masiva de usuarios desde Excel/CSV con vista previa y reporte por fila.
- Auditoría de acciones (cabecera y detalle) y registro/consulta de logs de error.

### Matrícula y pagos (`Gestion_Matricula_Pagos`)
- Periodos de matrícula por año académico.
- Registro de matrícula con asignación de sección y cambio de sección.
- Carga masiva de matrículas con vista previa y confirmación.
- Emisión de compromisos de pago de matrícula y pensiones (individual y por lote).
- Registro de pagos, validación o rechazo por administración y consulta de pagos del apoderado.
- Devoluciones por matrícula cancelada.
- Cálculo de vacantes y métricas por estado.

### Gestión académica y evaluación (`Gestion_Academica_Motor_Evaluacion`)
- Años académicos, grados, secciones (con docente tutor obligatorio) y bimestres.
- Cursos y competencias por curso.
- Asignaciones de docentes a cursos/secciones y listado de estudiantes por asignación.
- Evaluaciones por docente asignado y registro de notas.
- Notas por competencia y progreso acumulado.
- Libretas parciales de notas: vista previa, generación y descarga en **PDF**, con revisión de notas.

### Asistencia (`Gestion_Asistencia`)
- Registro de asistencia de estudiantes por sesión de clase.
- Registro de asistencia de docentes con tolerancia configurable.
- Historial de asistencia para docentes, estudiantes y apoderados.
- Reportes de inasistencias y tardanzas con detalle por estudiante.
- Cierre automático de sesiones de asistencia mediante tarea programada.

### Matriz de horarios (`Gestion_Matriz_Horarios`)
- Aulas y bloques horario.
- Sesiones de clase con validación de cruces de docente, aula y sección.
- Generación y vista previa de horarios, gestión de sesiones omitidas.
- Carga masiva de bloques y exportación de borradores.
- Visualizador semanal del horario por sección, docente, estudiante o apoderado.

### Infraestructura de servicios (`Infraestructura_Servicios`)
- Operaciones masivas asíncronas con ejecutores acotados y progreso consultable en `/api/v1/operaciones-masivas`.
- Envío de correo (con dominios de prueba simulados) y almacenamiento de archivos en Cloudinary.
- Generación de Excel/PDF y utilidades compartidas.

---

## Arquitectura

### Backend

Aplicación Spring Boot organizada por dominios. Cada dominio sigue la misma separación interna:

```
com.educoders
├── Gestion_Academica_Motor_Evaluacion   (dominio · persistencia · presentacion · servicio)
├── Gestion_Asistencia                   (dominio · persistencia · presentacion · servicio)
├── Gestion_Matricula_Pagos              (dominio · persistencia · presentacion · servicio)
├── Gestion_Matriz_Horarios              (dominio · persistencia · presentacion · servicio)
├── Seguridad_Auditoria                  (dominio · persistencia · presentacion · seguridad · servicio)
├── Matricula_Pagos
├── Infraestructura_Servicios            (dto · enums · operaciones · servicio · util)
└── config                               (seguridad, CORS, async, scheduling)
```

- `dominio`: entidades JPA.
- `persistencia`: repositorios Spring Data.
- `servicio`: reglas de negocio y transacciones.
- `presentacion`: controladores REST y DTOs de request/response.
- La seguridad de endpoints se centraliza en `config/SeguridadConfig.java` con `requestMatchers` explícitos por rol.
- Las operaciones pesadas se ejecutan con el patrón de `OperacionMasivaService` (ejecutores acotados y sondeo de progreso).
- Configuración en `backend/src/main/resources/application.properties` (variables de entorno), con `spring.jpa.hibernate.ddl-auto=validate` sobre un esquema MySQL externo.

### Frontend

SPA en React con arquitectura orientada a funcionalidades:

- Cadena de arranque: `index.html` → `src/principal.jsx` → `src/Aplicacion.jsx` → `src/app/EnrutadorAplicacion.jsx` → `src/app/rutas/index.jsx`.
- Las rutas de cada módulo se autodescubren con `import.meta.glob('../../features/*/routes.jsx')`.
- La barra lateral, los títulos, las migas de pan y la pantalla de inicio por rol salen de `src/app/navegacion/navegacion.config.js`.
- Cada funcionalidad vive en `src/features/<modulo>/` con sus páginas, componentes, servicios y pruebas colocadas (`*.test.js(x)`).
- Cliente HTTP central (`src/shared/api/clienteHttp.js`): `solicitar()` no lanza excepciones, deduplica GET concurrentes, aplica caché, invalida en escrituras y ante un `401` cierra la sesión y redirige al login.
- Estilos con CSS Modules y tokens de diseño en `src/shared/styles/tokens.css`.
- Código, archivos y nombres de funciones/variables en español.

Módulos del frontend: `autenticacion`, `usuarios`, `matriculas`, `pagos`, `cursos`, `evaluaciones`, `libreta-notas`, `asistencia`, `rendimiento`, `horarios`, `grados-secciones`, `auditoria`, `log-errores`.

---

## API REST

Prefijo base: `/api/v1`. Principales grupos de endpoints:

| Grupo | Ruta base |
| :--- | :--- |
| Autenticación | `/api/v1/auth` |
| Usuarios, docentes, estudiantes, apoderados | `/api/v1/usuarios`, `/api/v1/usuarios/docentes`, `/api/v1/usuarios/estudiantes`, `/api/v1/usuarios/apoderados` |
| Carga masiva de usuarios | `/api/v1/usuarios/carga-masiva` |
| Años académicos, grados, secciones, cursos | `/api/v1/anios-academicos`, `/api/v1/grados`, `/api/v1/secciones`, `/api/v1/cursos` |
| Competencias y asignaciones | `/api/v1/cursos/{idCurso}/competencias`, `/api/v1/asignaciones-curso` |
| Evaluaciones, notas y competencias | `/api/v1/evaluaciones`, `/api/v1/evaluaciones/{idEvaluacion}/notas`, `/api/v1/notas-competencias` |
| Libretas y revisión de notas | `/api/v1/libretas`, `/api/v1/estudiantes/{idEstudiante}/libretas`, `/api/v1/estudiantes/{idEstudiante}/revision-notas` |
| Matrículas, pagos y compromisos | `/api/v1/matriculas`, `/api/v1/pagos`, `/api/v1/compromisos-pago` |
| Asistencia y reportes | `/api/v1/asistencias`, `/api/v1/asistencias/reportes` |
| Horarios | `/api/v1/aulas`, `/api/v1/bloques-horario`, `/api/v1/sesiones-clase` |
| Operaciones masivas | `/api/v1/operaciones-masivas` |
| Auditoría y logs de error | `/api/v1/auditorias`, `/api/v1/admin/logs-error` |

---

## Base de datos

Motor **MySQL**. El esquema se distribuye como scripts SQL en esta carpeta (no hay migraciones automáticas en el repositorio; el backend valida las entidades contra el esquema existente).

### Scripts incluidos

| Archivo | Descripción |
| :--- | :--- |
| `EduCoders_BD_MySQL_v3.1.sql` | Esquema relacional (versión 3.1). |
| `EduCoders_BD_MySQL_v3.2.sql` | Esquema relacional actualizado (versión 3.2). |
| `Scripts_Inserts_Educoders_v4.3.sql` | Datos de prueba: usuarios demo, años académicos, bimestres, cursos, competencias, secciones, matrículas, pagos, horarios y asistencia. |
| `Script_set_estado_periodo_matricula.sql` | Ajusta el periodo de matrícula a estado anterior, vigente o posterior para pruebas. |
| `Test_Generacion_Libreta.sql` | Datos de prueba para la generación de libretas de notas. |

### Tablas (33)

- **Usuarios y seguridad:** `usuarios`, `administradores`, `docentes`, `apoderados`, `estudiantes`, `tokens_restablecimiento`.
- **Académico:** `anios_academicos`, `grados`, `bimestres`, `secciones`, `cursos`, `competencias`, `asignaciones_curso`.
- **Matrícula y pagos:** `periodos_matricula`, `matriculas`, `compromisos_pago`, `pagos`, `devoluciones`.
- **Evaluación:** `evaluaciones`, `notas`, `libretas_notas`, `notas_competencia`.
- **Horarios y asistencia:** `aulas`, `bloques_horario`, `sesiones_clase`, `asistencias_estudiante`, `asistencias_docente`, `reportes_inasistencias`, `detalles_reporte_inasistencia`.
- **Auditoría y monitoreo:** `auditorias`, `detalles_auditoria`, `logs_error`.

---

## Stack tecnológico

### Backend
- Java 17 · Spring Boot 3.3.5 · Maven
- Spring Web, Spring Data JPA, Spring Validation, Spring Security
- JWT con JJWT 0.12.6
- MySQL Connector/J
- Spring Mail
- Cloudinary HTTP 5
- Apache PDFBox 3 (libretas en PDF)
- Apache POI 5 + Commons CSV (carga masiva Excel/CSV)
- Docker (imagen multietapa, expone el puerto `10000`)

### Frontend
- React 18 · React Router 7 · Vite 8
- CSS Modules y tokens de diseño propios
- Vitest 5 · Testing Library · jsdom
- Vercel (rewrites SPA en `vercel.json`)

---

## Estructura del proyecto

```
Sistema de Información Web para la Gestión Integral de un Colegio de Educación Secundaria/
├── README.md                       ← este archivo
├── Back/
│   └── Backend-Ingesoft---G3/
│       ├── AGENTS.md               ← convenciones y notas del backend
│       └── backend/
│           ├── pom.xml
│           ├── Dockerfile
│           └── src/main/java/com/educoders/...
├── Front/
│   └── Proyecto-Ingesoft---G3/
│       ├── AGENTS.md               ← convenciones y notas del frontend
│       └── frontend/
│           ├── package.json
│           ├── vite.config.js
│           ├── vercel.json
│           └── src/...
├── Diagrama de Clases/             ← capturas del diagrama de clases
├── EduCoders_BD_MySQL_v3.1.sql
├── EduCoders_BD_MySQL_v3.2.sql
├── Scripts_Inserts_Educoders_v4.3.sql
├── Script_set_estado_periodo_matricula.sql
├── Test_Generacion_Libreta.sql
└── Historias de Usuario - Educoders.xlsx
```

---

## Puesta en marcha local

### Prerrequisitos

- Java 17 y Maven
- MySQL con el esquema cargado (scripts de esta carpeta)
- Node.js y npm

### Backend

1. Crear la base de datos y ejecutar el esquema y los inserts:

   ```sql
   -- En una instancia MySQL local
   SOURCE EduCoders_BD_MySQL_v3.2.sql;
   SOURCE Scripts_Inserts_Educoders_v4.3.sql;
   ```

2. Exportar las variables de entorno requeridas por `application.properties`:

   | Variable | Uso |
   | :--- | :--- |
   | `PORT` | Puerto de la API (por ejemplo `8080` o `10000`). |
   | `DB_URL`, `DB_USERNAME`, `DB_PASSWORD` | Conexión MySQL. |
   | `JWT_SECRET`, `JWT_EXPIRATION` | Firma y vigencia del token JWT. |
   | `MAIL_HOST`, `MAIL_PORT`, `MAIL_USERNAME`, `MAIL_PASSWORD`, `MAIL_FROM` | Envío de correos. |
   | `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET` | Almacenamiento de archivos. |

   > `backend/.env` está ignorado por git y Spring Boot no lo carga automáticamente: las variables deben estar en el entorno del proceso.

3. Ejecutar desde `Back/Backend-Ingesoft---G3/backend`:

   ```powershell
   mvn spring-boot:run
   # o compilar y empaquetar
   mvn -DskipTests package
   ```

### Frontend

1. Crear `Front/Proyecto-Ingesoft---G3/frontend/.env` (ignorado por git):

   ```env
   VITE_URL_BASE_API=http://localhost:8080/api/v1
   VITE_USAR_MOCK=false
   ```

2. Desde `Front/Proyecto-Ingesoft---G3/frontend`:

   ```powershell
   npm ci
   npm run dev
   ```

   La aplicación queda en `http://localhost:5173`. En desarrollo, Vite redirige las llamadas `/api/v1` al backend configurado; en producción se usa la URL completa de `VITE_URL_BASE_API`.

### Credenciales de prueba

El script `Scripts_Inserts_Educoders_v4.3.sql` crea usuarios ficticios con la contraseña `123456`:

| Usuario | Rol |
| :--- | :--- |
| `admin` | Administrador |
| `juan`, `maria` | Docente |
| `carlos` | Apoderado |
| `luis`, `ana` | Estudiante |

---

## Pruebas

### Backend

```powershell
# Desde Back/Backend-Ingesoft---G3/backend
mvn test

# Una clase o método específico
mvn -Dtest=MatriculaServiceImplTest test
mvn -Dtest=MatriculaServiceImplTest#nombreMetodo test
```

El suite por defecto incluye pruebas unitarias y de seguridad/HTTP (`@WebMvcTest`). Las pruebas contra MySQL real y los benchmarks están deshabilitados salvo que se active su propiedad de sistema (`-Dtest.bd=true`, `-Dbench.usuarios=true`, etc.) y se cuente con las variables de entorno y una base accesible.

### Frontend

```powershell
# Desde Front/Proyecto-Ingesoft---G3/frontend
npm test

# Un archivo específico
npm test -- src/features/usuarios/services/usuariosService.test.js
```

Las pruebas usan Vitest + jsdom y están colocadas junto al código. El suite completo consume bastante memoria; si falla por memoria, ejecuta por archivo o con `--maxWorkers=1 --no-file-parallelism`.

---

## Despliegue

- **Frontend:** desplegado en **Vercel** en <https://proyecto-ingesoft-g3-olive.vercel.app/iniciar-sesion>. `frontend/vercel.json` reescribe cualquier ruta a `/index.html` para permitir enlaces profundos de React Router. En producción se debe configurar `VITE_URL_BASE_API` con la URL pública del backend.
- **Backend:** incluye `backend/Dockerfile` (compila con Maven y ejecuta con JRE 17); expone el puerto `10000`. En producción el origen permitido por CORS está configurado en `SeguridadConfig` (dominio de Vercel y `localhost:5173`).

---

## Documentación y recursos

- [`Historias de Usuario - Educoders.xlsx`](Historias%20de%20Usuario%20-%20Educoders.xlsx): historias de usuario priorizadas (Must/Should) de todos los módulos.
- [`Diagrama de Clases/`](Diagrama%20de%20Clases): capturas del diagrama de clases del sistema.
- [`Back/Backend-Ingesoft---G3/AGENTS.md`](Back/Backend-Ingesoft---G3/AGENTS.md) y [`Front/Proyecto-Ingesoft---G3/AGENTS.md`](Front/Proyecto-Ingesoft---G3/AGENTS.md): convenciones, comandos y advertencias técnicas de cada proyecto.
- [`Front/Proyecto-Ingesoft---G3/frontend/src/features/grados-secciones/README.md`](Front/Proyecto-Ingesoft---G3/frontend/src/features/grados-secciones/README.md): notas del módulo de grados y secciones.

---

## Equipo

- Mikel Polack Espinoza		
- Alonso Gutierrez Aguirre		
- Fernando Luis Facundo		
- Matías Maldonado Marroquín 	
- Fernando Ramirez La Torre		
- Ricardo Suarez Sanchez 	 	
- Renzo Tinoco Seperak 		
- Leonardo Tueros Rodriguez	 	
- Javier Vilca Paredes				
- David Zapata Zegarra			

_Proyecto académico — Ingeniería de Software, Grupo 3._
