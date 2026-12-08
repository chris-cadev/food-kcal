# Tasks

## 1. Config y trigger móvil

- [x] 1.1 Crear `api_config.dart` (`API_BASE_URL` por `fromEnvironment`, `hasApi`) y cablear sync automático al abrir en `HomeScreen` con fallo silencioso, y verificar con `flutter test` que con y sin api la apertura no rompe
- [x] 1.2 Permitir cleartext solo en `src/debug/AndroidManifest.xml` y verificar que `src/main` no contiene `usesCleartextTraffic`

## 2. Tasks mise dev-loop

- [x] 2.1 Añadir `dev:mobile:emu` (`10.0.2.2`), `dev:mobile` (LAN resuelta al invocar) y `dev:all` (api + móvil en paralelo), y verificar `mise run build:all` y `lint:all` en verde
- [ ] 2.2 Probar en emulador `pallets_api36` y físico por WiFi que un log aparece enriquecido tras abrir, y documentar `adb reverse` como alternativa
