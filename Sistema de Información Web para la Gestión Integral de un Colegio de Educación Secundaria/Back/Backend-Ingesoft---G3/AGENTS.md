# AGENTS.md

## Layout and toolchain
- Single Spring Boot 3.3.5 / Java 17 Maven app under `backend/`; root `README.md` is empty. No Maven wrapper, CI workflows, lint, or formatter config — Maven is the only verification tool.
- Run every Maven command from `backend/`; there is no root build.
- Entrypoint: `backend/src/main/java/com/educoders/EduCodersApplication.java`. Feature packages (`Gestion_*`, `Seguridad_Auditoria`, `Infraestructura_Servicios`) each use `dominio/ persistencia/ presentacion/ servicio/`.

## Commands
- `mvn test` — default suite: unit tests plus `@WebMvcTest` security/HTTP slices. Real-DB and benchmark tests are skipped unless their system property is set.
- `mvn -Dtest=MatriculaServiceImplTest test` — one class; append `#methodName` for one test.
- `mvn -Dtest=AuditoriaBdIntegracionTest -Dtest.bd=true test` — real-MySQL tests (needs env vars and a reachable schema). Other gates: `bench.usuarios`, `bench.horarios`, `bench.confirmar`, `bench.http`, `bench.archivo` (see `@EnabledIfSystemProperty` in `src/test/java`).
- `mvn -DskipTests package` — compile/package (this is exactly what `backend/Dockerfile` runs); image exposes port `10000`.

## Configuration gotchas
- `backend/src/main/resources/application.properties` is authoritative. `application.properties.example` is stale (`DB_USER` vs `DB_USERNAME`, `ddl-auto=update` vs `validate`); do not copy it.
- Required env vars: `PORT`, `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`, `JWT_SECRET`, `JWT_EXPIRATION`, `MAIL_HOST`, `MAIL_PORT`, `MAIL_USERNAME`, `MAIL_PASSWORD`, `MAIL_FROM`, `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET`. `backend/.env` is gitignored and **not** auto-loaded by Spring Boot — load it into the process environment before boot/run or DB tests. Per-developer overrides belong in gitignored `backend/application-dev.properties` with the `dev` profile.
- `JwtService` injects `${JWT_SECRET}` and `${JWT_EXPIRATION}` directly; the `app.jwt.*` keys in `application.properties` are not wired to it. Changing `app.jwt.expiration` does not change token lifetime.
- `spring.jpa.hibernate.ddl-auto=validate` and there are no migrations/schema files in the repo: the MySQL schema is external/shared. Entity changes require a coordinated schema change outside this repository.
- CORS is configured in two places: `SeguridadConfig.corsConfigurationSource` (Vercel origin + `localhost:5173`) and `ConfiguracionCors` (`localhost`/`127.0.0.1` ports 3000 and 5173). Update both when changing CORS behavior.

## Conventions worth preserving
- Endpoint authorization is centralized in `src/main/java/com/educoders/config/SeguridadConfig.java` via explicit `requestMatchers`; unmatched paths only require authentication (`anyRequest().authenticated()`), and `/api/v1/asistencias/**` is `denyAll` unless matched earlier. Add a matcher and a test under `src/test/java/com/educoders/config/` when adding an endpoint.
- Bulk create/import endpoints run through `Infraestructura_Servicios.operaciones.OperacionMasivaService` (bounded executors in `AsyncConfig`, progress polled at `/api/v1/operaciones-masivas`). Follow that pattern instead of unbounded `@Async` work.
- Scheduled jobs (`AsistenciaCierreJob`, cleanup in `OperacionMasivaService`) run in any full application context because `SchedulingConfig` enables scheduling; account for them in integration tests.
