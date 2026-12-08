# Proposal

## Why

Los flows Maestro actuales solo usan taps por coordenadas y screenshots sin asserts: pasan aunque la pantalla salga en negro y se rompen en otro tamaño de pantalla. BitePal demuestra que con `resource-id` + `assertVisible` sí se puede. Hay que llevar los e2e al estándar de la industria sin reescribir su estructura.

## What Changes

- `Semantics` con labels estables en terminal widgets (`TermPanel`, `TermBar`, `HpBlocks`, command bar `[HOY]/[RETOS]/[STATS]/[+]`, `[+LOG]`, `[VER_TODO]`) para que Maestro seleccione por texto.
- Recablear los 3 flows (`00-launch`, `01-tabs`, `02-addlog`) a `tapOn: text` + `assertVisible` + `extendedWaitUntil`, manteniendo coordenadas solo como fallback documentado (shutter de cámara).
- `launchApp` hermético con `clearState: true` para que los logs no se acumulen entre corridas.
- Reporte junit + `tags: [smoke]` y documentación de corrida en `apps/mobile/maestro/README.md`.
- Corrige de paso el `BOTTOM OVERFLOWED BY 69 PIXELS` del add-sheet cazado por el e2e.

## Capabilities

### New Capabilities

- `e2e-maestro`: e2e Maestro con selectores por texto, asserts, hermeticidad y CI.

### Modified Capabilities

- Ninguna (specs/ está vacío; no toca lógica de negocio ni backend).

## Impact

- Afecta `apps/mobile/lib/core/widgets/term_widgets.dart`, pantallas con labels, `apps/mobile/maestro/*.yaml` y docs. Sin cambios visuales ni de backend.
- Riesgo: labels visibles para lectores de pantalla cambian el árbol de accesibilidad; se verifica con `flutter test` + dump ADB.
