# Proposal

## Why

El `index.html` de Open Design consolida la réplica terminal completa (Hoy, Log, Stats, Retos, Metas + 10 sheets), pero `apps/mobile` solo implementa un subconjunto: HUD básico de 3 tabs, `LogSheet` simple y Stats mínimo. Sin paridad, el físico diverge del diseño validado y el flujo de detalle IA queda huérfano.

## What Changes

- Paridad Hoy con diseño: card Quemadas (0 kcal, meta 209, +N excedente), fila Agua/Peso/Ayuno con sheets reales, diálogos Racha grid S12 y Health/Calc detalle.
- Plus sheet S104 con 5 opciones (Foto/Texto/Agua/Peso/Entreno) desde FAB y `[+LOG]`; Log como vista con tabs Foto/Texto + cola pending/enriched.
- Sheets Agua S20, Peso, Workout-search S105, Workout-detail S106 y hora S110 con registro que suma quemadas y actualiza Hoy.
- Stats completo S121–S133: nav semanal, total + 2x2, punt-line con promedio, macros apiladas x7, cal-bars, ayuno/agua vacíos, proteínas/fibra, diversidad top10 con skeleton → registros, peso un punto.
- Metas como cuarto tab con validación calorías 800–6000, pasos 1000–50000, switch ayuno Ligero/Clásico, SeekBar agua, Recalcular deshabilitado en v0.x.
- Command bar de 4 tabs `[HOY][RETOS][STATS][_GOALS]` + FAB, radio 0 y glow solo en primaria.
- Fuera de alcance: flujo detalle comida/editor/ajuste/IA S94–S102 (lo cubre el change existente `food-detail-ia`, se reutiliza sin duplicar).

## Capabilities

### New Capabilities

- `workout-log`: registro de entrenamientos con búsqueda, detalle por minutos, selector de hora y suma de quemadas al HUD.

### Modified Capabilities

- `daily-hud`: agrega card Quemadas con meta y +N, sheets Agua/Peso/Entreno y Metas como tab en command bar.
- `log-flows`: agrega plus sheet S104, vista Log Foto/Texto y sheets de agua/peso/entreno-hora que actualizan el HUD.
- `stats-history`: agrega gráficas calorías, ayuno/agua, proteínas/fibra, diversidad top10 e ing-week y peso S121–S133.
- `goals-settings`: Metas pasa de pantalla por push a tab con validación de rangos y Recalcular deshabilitado.

## Impact

- Afecta `apps/mobile/lib/features/home`, `log`, `stats`, `goals`, `core/widgets` y `log_queue` (quemadas, agua ml, peso).
- Sin cambios de API ni Drift nuevo salvo campos de entreno si el diseño lo exige; todo local/offline-first.
- E2E Maestro físico-primero: humo existente debe seguir en verde; nuevos sheets requieren content-desc estables.
