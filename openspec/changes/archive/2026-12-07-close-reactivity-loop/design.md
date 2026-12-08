# Design

## Context

Ver proposal.md — Why. Estado actual: flechas guardan con `kcal 0/null`, HUD con barras fijas, stats sin filtro, Semanal fijo, agua meta/ingesta mezcladas. Ver specs `reactive-log/hud/progress`. Loop auditado con `grep onTap/onPressed/onChanged` + 3 pasadas hasta cierre.

## Goals / Non-Goals

**Goals:**
- Todo tap cambia estado visible o navega con feedback.
- `rest/macros/HP/agua/retos/stats` derivan de `log_queue`.
- Persistencia local sin backend en este change.

**Non-Goals:**
- Backend/sync, tienda/tamagochi, cámara/mic reales, `Recalcular` en físico.

## Decisions

- **`addFood(name,kcal,macros,amount,unit)`:** persiste kcal escaladas (`350*amount`); `addText` queda solo para texto libre. Alternativa: `enrich` posterior — se descarta porque el `rest` tardaría en moverse.
- **`kind` estricto + HitTest opaco:** `food/water/weight/workout/fasting`; flechas con `HitTestBehavior.opaque` y área mínima 48px. Alternativa: gestos sin área — se descarta porque causa misses.
- **Providers derivados únicos:** `calRest/consumed/hp/waterMl/retos/stats` leen `logQueueProvider`; HUD/retos/stats no calculan en UI.
- **Agua separada:** `goal_water` (%) meta vs `waterMl` ingesta; barra = ingesta/meta-ml.
- **Stats por semana real:** `weekOffset` filtra `createdAt` Lun-Dom, `perDay` por `weekday`; vacío sin fijos.
- **Mic con fallback:** `RECORD_AUDIO` opcional, texto siempre funciona.

## Risks / Trade-offs

- [Risk] Parseo UTC `Z`/`substring` → Mitigación: `DateTime.parse` + `formatTime` con fallback.
- [Risk] Doble `pop` + SnackBar con context muerto → Mitigación: `mounted` + messenger raíz.
- [Risk] Strings EN residuales → Mitigación: `grep Pieces/Add` + `app_strings.dart` ES.

## Migration Plan

1. Merge solo planning; implementación en `tasks.md`.
2. Rollback por grupo (log/hud/progress independientes).
3. Verificación: `flutter test`, `flutter analyze`, `mise run build:all`, ADB contra S11/S12/S14/S16/S17/S35.

## Open Questions

- Ninguna que bloquee specs o tasks.
