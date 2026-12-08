# Tasks

## 1. Cola sync-ready mobile

- [x] 1.1 Migrar Drift v1 a v2 con `updatedAt/dirty/retryCount/serverId` UTC y verificar con `flutter test` que una DB v1 conserva sus logs
- [x] 1.2 Añadir `clientId` estable + estados `pending/queued_for_sync/enriched_by_server` con backoff y verificar que sin red muestra `log saved_` y reintenta sin duplicar `id`
- [x] 1.3 Unificar `DayEntry` Dart/TS y verificar que `today.remote.ts` consume el mismo contrato con fallback a mocks

## 2. API Go mínima

- [x] 2.1 Scaffold `apps/api/` (`cmd/api/main.go` + `internal/{config,handler,store,model}` + `Dockerfile` + `.dockerignore`) con `GET /healthz`, `POST /v1/logs/batch` idempotente y `GET /v1/logs?since=` y verificar con `go test ./...` que el reenvío no duplica
- [x] 2.2 Añadir `POST /v1/enrich` stub con hook LLM y persistencia SQLite endurecido (WAL + snapshot a `BACKUP_DIR`) y verificar que web y móvil reciben `kcal/macros`
- [x] 2.3 Cablear `mise run dev:api`, `turbo build` y `pnpm-workspace` y verificar con `mise run build:all` en verde
