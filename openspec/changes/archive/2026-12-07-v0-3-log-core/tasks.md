# Tasks

## 1. Móvil — cola y captura

- [x] 1.1 Modelo Drift `PendingLog` + migración inicial y verificar `flutter analyze` sin errores
- [x] 1.2 Bottom sheet agregar (scan/buscar/describir/quick) con mic y verificar apertura en emulador `pallets_api36` vía `adb`
- [x] 1.3 Modal ingrediente (kcal/C/F/P, Piezas/Gramos, stepper, Agregar) y verificar crea pending visible en lista
- [x] 1.4 Deep-links `app://log/scan`, `app://log/text` con go_router + shortcuts.xml y verificar con `adb shell am start`

## 2. Móvil — Home Hoy

- [x] 2.1 Lista Hoy (nombre, kcal, pending/enriched) + Ver todo y verificar con 2 logs fake en emulador
- [x] 2.2 Enriquecimiento simulado local y verificar pending pasa a enriched con kcal/macros

## 3. Web — visor día

- [x] 3.1 Página día lectura (lista + estado) con datos mock y verificar `mise run lint:all` en verde
- [x] 3.2 Verificar `mise run build:all` en verde y carga ligera sin Wasm
