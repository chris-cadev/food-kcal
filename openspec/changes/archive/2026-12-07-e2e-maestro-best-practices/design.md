# Design

## Context

Ver proposal.md — Why. Estado actual: `uiautomator dump` sale todo `android.view.View` sin `text`; 3 flows por coordenadas (`y=2300`) con screenshots raciales; sin `clearState`, asserts ni junit. Ver spec `e2e-maestro`. BitePal usa `id: ".*main_tab_.*"` + `assertVisible` como referencia.

## Goals / Non-Goals

**Goals:**
- Selectores por texto en los 3 flows sin cambiar su estructura.
- Hermeticidad y reporte CI con el mismo comando `maestro test`.
- Eliminar el overflow del sheet.

**Non-Goals:**
- Lógica de negocio, backend/sync, Maestro Cloud, tests de cámaras reales.

## Decisions

- **`Semantics(label:)` en terminal widgets:** `TermPanel`/`TermBar`/`HpBlocks`/command bar exponen `[HOY]`, `[RETOS]`, `[STATS]`, `[+LOG]`, `CAL_RESTANTES`. Alternativa: `resource-id` nativo por platform-channel — se descarta por sobrecosto; Flutter Semantics ya alimenta el árbol de accesibilidad que lee Maestro.
- **Recablear flows a texto + `extendedWaitUntil`:** cada `tapOn: point` pasa a `tapOn: text` con `extendedWaitUntil: visible:` previo y `assertVisible` posterior. Alternativa: porcentajes (`point: 50%,85%`) — se descarta porque sigue a ciegas y no afirma nada.
- **`launchApp: clearState: true` + `tags: [smoke]`:** una línea por flow; junit vía `maestro test --format junit`. Alternativa: limpiar DB a mano por ADB — se descarta porque no escala en CI.
- **Overflow:** envolver el contenido del sheet en `SingleChildScrollView` con scroll hasta `Escanear`; coordenadas del shutter quedan como único `point:` documentado.

## Risks / Trade-offs

- [Risk] Labels alteran lectores de pantalla → Mitigación: labels = texto visible, sin duplicar; verificar con dump ADB.
- [Risk] `extendedWaitUntil` con timeout largo en CI lento → Mitigación: timeout 10s por defecto, solo en asserts de pantalla.
- [Risk] `clearState` borra la DB del dev si se apunta al dispositivo equivocado → Mitigación: flows solo contra EMU/palets o dispositivo de test, nunca el daily driver sin aviso.

## Migration Plan

1. Merge solo planning; implementación en `tasks.md`.
2. Rollback: revert de labels + flows a coordenadas; el e2e viejo sigue en git.
3. Verificación: `flutter test`, `flutter analyze`, `maestro test apps/mobile/maestro/` 3/3 con screenshots sin negro, `grep -r "point:"` solo en shutter.

## Open Questions

- Ninguna que bloquee specs o tasks.
