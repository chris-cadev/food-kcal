# Proposal

## Why

El servicio api corre en local (`mise run dev:api`) pero el móvil no puede hablar con él: no hay `API_BASE_URL` configurable, `syncWithApi` no tiene trigger y Android bloquearía el `http://` de desarrollo. Sin este puente, el flujo offline-first con enrich real no se puede probar en dispositivo.

## What Changes

- Configuración `API_BASE_URL` en el móvil vía `--dart-define` (vacío = modo local actual, sin cambios de comportamiento).
- Sync automático al abrir la app cuando hay api configurada; sin red o sin api, la UI sigue mostrando `log saved_` inmediato y la cola reintenta con backoff.
- Tasks mise `dev:mobile` (WiFi/LAN), `dev:mobile:emu` (emulador) y `dev:all` (api + móvil) sin hosts hardcodeados: la LAN se resuelve al invocar.
- Cleartext `http://` permitido solo en el manifest debug; main/release intactos.

## Capabilities

### New Capabilities

- `dev-sync`: sincronización automática al abrir la app cuando hay api configurada, con fallback offline silencioso.

### Modified Capabilities

- Ninguna (specs/ está vacío; `sync-queue`/`sync-api` de `backend-sync-go` no cambian requisitos, solo se consumen).

## Impact

- Afecta `apps/mobile/lib/core/config/api_config.dart` (nuevo), `apps/mobile/lib/features/home/home_screen.dart` (trigger), `apps/mobile/android/app/src/debug/AndroidManifest.xml`, `mise.toml` (tasks dev).
- Sin cambios en el contrato `DayEntry` ni en el api; sin cambios visuales salvo el estado resultante del sync.
