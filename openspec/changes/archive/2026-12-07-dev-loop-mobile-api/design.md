# Design

## Context

Ver proposal.md — Why. Estado actual: `mise.toml` tiene `dev:api` y `dev:mobile` separados sin puente; `syncWithApi(baseUrl)` existe en `log_queue.dart` sin llamadas; AndroidManifest sin cleartext; `adb` no disponible en esta máquina. Ver spec `dev-sync` para el contrato.

## Goals / Non-Goals

**Goals:**
- Un comando por entorno (emulador / físico WiFi) que levante el dev-loop completo sin editar código.
- Sync al abrir invisible cuando todo va bien e invisible cuando no hay red.

**Non-Goals:**
- `adb reverse` (sin `adb` aquí no es verificable; queda documentado como alternativa).
- Botón manual de sync, logs de sync en UI, TLS local (mkcert queda fuera de v0.x).

## Decisions

- **`--dart-define=API_BASE_URL` + `String.fromEnvironment` con default `''`:** vacío = modo local idéntico al actual. Alternativa: config file en assets — se descarta porque obligaría a rebuild por entorno y puede filtrarse al repo.
- **Resolución de host al invocar, no en archivos:** emulador usa `10.0.2.2` fijo (alias documentado del emulator); físico WiFi resuelve la LAN del host (`hostname -I`) en el task. Ningún `.dart`, `mise.toml` o manifest contiene IPs. Alternativa: IP fija en task — se descarta porque la LAN cambia.
- **Trigger en `HomeScreen.initState` (una vez, `hasApi` guard):** respeta offline-first, cero botones. Alternativa: botón manual — descartada por decisión explícita (automático al abrir).
- **Cleartext solo en `src/debug/AndroidManifest.xml`:** `usesCleartextTraffic="true"` jamás en main/release. Alternativa: `networkSecurityConfig` con dominios — sobrediseño para dev local.
- **`dev:all` con procesos en paralelo foreground:** `dev:api` y `dev:mobile` corren juntos; Ctrl+C los baja. Alternativa: background detached — se descarta porque los logs se pierden.

## Risks / Trade-offs

- [Risk] LAN del host cambia y el físico no conecta → Mitigación: el task la resuelve en cada invocación y el fallo es silencioso por spec.
- [Risk] `10.0.2.2` no existe fuera del emulator oficial → Mitigación: task separada `dev:mobile:emu`, documentada como solo-emulador.
- [Risk] Cleartext debug filtrado a release → Mitigación: cambio solo en `src/debug/`, grep en CI que `src/main` no contenga `usesCleartextTraffic`.

## Migration Plan

1. Merge solo planning; implementación en `tasks.md`.
2. Rollback: no pasar `--dart-define` deja el modo local exacto de hoy.
3. Verificación: `flutter test` (sync con api configurada y sin ella), `svelte-check` no afectado, `mise run build:all` en verde, prueba manual en emulador `pallets_api36` y físico por WiFi.

## Open Questions

- Ninguna que bloquee specs o tasks.
