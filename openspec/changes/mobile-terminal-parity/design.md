# Design

## Context

Ver propuesta: paridad con `index.html` reutilizando `TerminalTokens`, `TermPanel`, `logQueueProvider` y navegación actual de 3 tabs. Restricciones: v0.x sin compras, sin `Recalcular plan` en físico, e2e Maestro físico-primero, código EN y UI ES.

## Goals / Non-Goals

**Goals:**

- Hoy con Quemadas y sheets Agua/Peso/Entreno/Hora coherentes con el HUD.
- Log como vista Foto/Texto + plus sheet S104 sin duplicar `food-detail-ia`.
- Stats S121–S133 con CustomPainter y Metas como cuarto tab.

**Non-Goals:**

- Detalle comida S94–S102 (change `food-detail-ia`).
- Backend, sync real o tienda BiteCoins.

## Decisions

- **Estado en Riverpod existente:** extender `logQueueProvider` con quemadas (`kcal`, `min`) y agua ml en vez de nuevo store; alternativa descartada: Drift nuevo — innecesario para demo local.
- **Sheets con `showModalBottomSheet` + `TermPanel`:** reutiliza tema radio 0; alternativa descartada: `go_router` a pantallas — rompe el gesto "toca fuera/X/Esc cancela".
- **Gráficas Stats con CustomPainter + bloques:** punt-line y barras apiladas se dibujan sin paquete externo; alternativa descartada: `fl_chart` — peso y estilo no terminal.
- **Command bar a 4 tabs:** `[HOY][RETOS][STATS][_GOALS]` mantiene `TermCommandBar`; Metas deja de ser push del engrane pero el engrane sigue como atajo.
- **Content-desc estables para Maestro:** cada sheet y CTA conserva `Semantics(label)` ya usado en `[+LOG]`/`[VER_TODO]`.

## Risks / Trade-offs

- [Risk] Press-and-hold tooltips en Flutter vs `pointerdown 350ms` del HTML → Mitigación: `GestureDetector onLongPress` con `Tooltip`.
- [Risk] Skeleton 900ms de ing-week flaky en e2e → Mitigación: `Semantics` de cargado/listado y `maestro` con `extendedWaitUntil`.
- [Risk] Quemadas +N altera `calRestProvider` y rompe tests dorados → Mitigación: unit test de `rest = meta - comido + excedente`.

## Migration Plan

- Cambio aditivo por tabs/sheets; rollback = revert del change. Sin migración Drift salvo que se añada tabla entreno (entonces `drift_dev` + `build_runner`).

## Open Questions

- Ninguna que cambie specs o tareas; la tasa kcal/min (fútbol 9.83, caminata 5.03) se toma del HTML como constante demo.
