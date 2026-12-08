# Design

## Context

Ver proposal.md — Why. Estado actual: Drift v1 sin `updatedAt/dirty/retry/serverId`, `enrich` falso local, `today.remote.ts` vacío y `+page.server.ts` con mocks. Ver specs `sync-queue` y `sync-api` para el contrato.

## Goals / Non-Goals

**Goals:**
- Offline-first real con reintentos y migración segura en teléfonos ya instalados.
- Servicio api mínimo, idempotente y desplegable como binario único (implementado en Go, sin marcas de lenguaje en rutas ni nombres).

**Non-Goals:**
- Auth con cuentas, LLM real, fotos binarias, push. `deviceId` anónimo y macros stub en esta iteración.
- Framework web Go (chi/echo/gin): std `net/http` basta para 3-5 endpoints; solo se reconsidera si el routing con params se vuelve incómodo.

## Decisions

- **Drift v1 a v2 con 4 columnas:** `updatedAt TEXT UTC`, `dirty BOOL`, `retryCount INT`, `serverId TEXT nullable` más `clientId` estable en prefs. Alternativa: borrar y recrear — se descarta porque perdería logs del usuario.
- **Outbox + backoff en `log_queue`:** `pending` local inmediato, `queued_for_sync` al intentar red, `enriched_by_server` al confirmar. Alternativa: sync bloqueante — se descarta porque congela la UI sin red.
- **SQLite endurecido como única persistencia en v0.x (sin Postgres):** `modernc.org/sqlite` con `WAL mode + synchronous=NORMAL + busy_timeout=5s + foreign_keys=ON`, un solo writer (el servicio api), pool de lectura limitado, `UNIQUE(device_id, client_id)` para idempotencia e índices en `(device_id, updated_at)`. Postgres queda descartado en esta iteración — se reevaluará solo si las métricas (WAL size, latencia p95, backup window) lo exigen. Alternativa: SvelteKit como BFF único — se descarta porque acopla enrich/LLM al frontend.
- **Contrato `DayEntry` compartido:** `id/serverId/updatedAt/status/kcal/macros` idéntico en Dart y TS; `since` siempre UTC RFC3339.
- **Monorepo:** `apps/api/` con layout `cmd/api/main.go` + `internal/{config,handler,store,model}`, `mise run dev:api` (`go run ./cmd/api`), `turbo` task `build` (`go build`), health `GET /healthz`, `Dockerfile` multi-stage (build `golang:alpine` → run `distroless`).
- **Configuración solo por entorno (12-factor), cero hardcode:** toda dirección, puerto, host, path y secreto viene de env con default local. Ningún `.go`, `.dart`, `.ts`, `Dockerfile`, `mise.toml` o workflow contiene hosts (p. ej. `labserv002`), puertos fijos de prod ni rutas absolutas. El mismo artefacto (imagen/binario) se despliega en cualquier host cambiando solo el entorno.

  | Variable | Default local | Uso |
  |---|---|---|
  | `API_ADDR` | `:8080` | Puerto/escucha del servicio api |
  | `DATABASE_URL` | `sqlite://./data/foodkcal.db` | SQLite endurecido (única opción v0.x) |
  | `LOG_LEVEL` | `info` | Nivel de log (`slog`) |
  | `BACKUP_DIR` | `./data/backups` | Destino de snapshots SQLite |

  Arranque con validación: fallar rápido con `missing ENV X` en vez de nil misterioso. `[env]` de `mise.toml` solo aporta defaults de dev; prod lo inyecta el host/contenedor. Verificación: `grep -r labserv002 apps/ openspec/` devuelve cero resultados fuera de docs de deploy.

- **Reglas anti-caída (valen desde el día 1):** timeouts en todo (HTTP `Read/Write/IdleTimeout` + contexto con deadline por query), el api nunca hace `panic` por un query fallido (500 + log + sigue vivo), body máximo acotado por lote, rate limit blando por `deviceId`, `GET /healthz` chequea DB real (`SELECT 1`), contenedor con caps de memoria/CPU + `restart: unless-stopped`, backups con snapshot programado (+ Litestream si hay destino S3) y restore ensayado — un backup sin restore probado no existe.

## Risks / Trade-offs

- [Risk] Migración en Android ya instalado falla → Mitigación: migración probada en test con DB v1 real + fallback que conserva v1.
- [Risk] Duplicados por reintento → Mitigación: clave idempotente `(deviceId, clientId)` + respuesta con mapa completo.
- [Risk] Relojes desfasados → Mitigación: `updatedAt` servidor manda; cliente solo propone.
- [Risk] Clave LLM filtrada → Mitigación: enrich solo en servidor, móvil/web nunca ven la key.
- [Risk] Host/puerto hardcodeado filtra a prod → Mitigación: regla anti-hardcode (grep de hosts en CI) + config validada al arranque.
- [Risk] SQLite se corrompe o el disco se llena → Mitigación: WAL + `busy_timeout`, snapshot programado a `BACKUP_DIR`, restore ensayado, disco y memoria con alertas/caps; si el host muere, se levanta otro con el último snapshot.

## Migration Plan

1. Merge solo planning; implementación en `tasks.md`.
2. Rollback: si Go cae, móvil sigue local y web cae a mocks; si Drift v2 falla, conservar v1 y marcar sync pendiente.
3. Verificación: `flutter test`, `go test ./...`, `mise run build:all`, lote doble sin duplicados.

## Open Questions

- Ninguna que bloquee specs o tasks; el proveedor LLM se decide en el apply. Postgres solo vuelve a la mesa con métricas (WAL size, latencia p95, backup window) que lo justifiquen.
