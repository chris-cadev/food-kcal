# Proposal

## Why

La app actual solo guarda en Drift local con `status` pendiente/enriquecido falso y la web usa mocks. Sin backend no hay enrich real ni multi-dispositivo. Esta iteración crea la base sincronizable offline-first con backend Go mínimo para después conectar el LLM sin bloquear la UI.

## What Changes

- Migración Drift v1 a v2: columnas `updatedAt`, `dirty`, `retryCount`, `serverId` en `PendingLogs` con UTC y `clientId` estable por instalación.
- Estados de cola: `pending -> queued_for_sync -> enriched_by_server` con reintentos con backoff y `log saved_` inmediato aunque no haya red.
- Nuevo servicio `apps/api/`: binario único (implementado en Go con std `net/http`) con `POST /v1/logs/batch`, `GET /v1/logs?since=`, `POST /v1/enrich` (stub que devuelve macros y deja hook para LLM), persistencia SQLite endurecido vía `DATABASE_URL` (WAL + snapshots a `BACKUP_DIR`), auth anónima por `deviceId` en v0.
- Contrato compartido `DayEntry` entre Dart y TS: mismo `id/kcal/macros/status` para mobile y web.
- Web deja mocks y lee del servicio api mediante `today.remote.ts` con fallback offline.
- **BREAKING**: `createdAt` pasa a UTC ISO-8601; registros viejos locales se migran a UTC en la migración.

## Capabilities

### New Capabilities

- `sync-queue`: cola offline-first local con outbox, reintentos y estados sincronizables.
- `sync-api`: servicio api mínimo de batch, lectura incremental y enrich stub con persistencia y `deviceId`.

### Modified Capabilities

- Ninguna (specs/ está vacío; `terminal-theme`, `daily-hud`, `log-flows`, `challenges`, `stats-history`, `goals-settings` quedan intactas).

## Impact

- Afecta `apps/mobile/lib/data/*`, `apps/mobile/lib/features/log/log_queue.dart`, `apps/web/src/routes/*`, nuevo `apps/api/` con `mise run dev:api`, `turbo.json` y `pnpm-workspace`.
- Sin cambios visuales terminal; riesgo: migración Drift en teléfonos ya instalados, se mitiga con migración probada v1 a v2.
