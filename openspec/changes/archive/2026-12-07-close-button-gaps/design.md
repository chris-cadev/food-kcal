# Design

## Context

Ver proposal.md — Why. Estado actual: HUD con fijos, sheet con muertos, modales en inglés, retos/stats/goals estáticos. Ver specs `button-gaps-home/log/progress`. Sin backend en este change.

## Goals / Non-Goals

**Goals:**
- Cablear navegación existente (Historial, racha, Hoy, Goals) sin nuevas rutas backend.
- Guardar cantidades reales con `kind` correcto y modal ES.
- Derivar HUD/retos/stats de `log_queue` con persistencia local (SharedPreferences/Drift).

**Non-Goals:**
- Backend/sync, tienda/tamagochi, cámara/mic reales, `Recalcular plan` en físico.

## Decisions

- **Navegación con GoRouter + `HistoryScreen` existente:** `VER_TODO/Hoy/racha/engrane` hacen `push` a pantallas ya creadas. Alternativa: tabs nuevos — se descarta porque duplica rutas.
- **`kind` real en `log_queue`:** `addWater/addWeight/addWorkout/startFasting` en vez de `addText` genérico; migración no rompe porque viejos `text` se tratan como `food`. Alternativa: tabla por tipo — se descarta por sobrediseño en v0.x.
- **Derivados en providers Riverpod:** `hpProvider/calRestProvider/retosProvider/statsProvider` leen `logQueueProvider`; HUD deja fijos. Alternativa: calcular en UI — se descarta porque duplica lógica en retos/stats.
- **Persistencia goals local:** `SharedPreferences` para cal/macros/pasos/ayuno/agua; peso como log `kind=weight`. Alternativa: Drift nueva tabla — se descarta hasta el backend.
- **Modal guarda comida real:** nuevo `addFood(name, kcal, macros, amount, unit)` en vez de `addText`; el modal ya escala `_kcal=350*amount`, ahora lo persiste. Alternativa: llamar `enrich` después — se descarta porque duplica writes y el `rest` tarda en moverse.
- **Stats filtra por semana:** `weekOffset` filtra `createdAt` por rango Lun-Dom, `perDay` agrupa por `weekday`, score/macros derivan o se ocultan en vacío. Alternativa: traer todo y solo cambiar título — se descarta porque miente (gap actual).
- **Mic con `permission_handler` + fallback:** si se deniega, texto sigue; `RECORD_AUDIO` declarado pero no bloqueante.
- **Agua meta vs ingesta separadas:** `goal_water` (%) es meta, `waterMlProvider` (ml de `kind=water`) es ingesta; la barra del HUD usa ingesta/meta-ml, no el % fijo.

## Risks / Trade-offs

- [Risk] `createdAt.substring(11,16)` revienta con UTC `Z` → Mitigación: formateo con `DateTime.parse` + fallback.
- [Risk] Strings EN restantes → Mitigación: barrido `grep -r Pieces/Add` + `l10n/app_strings.dart` en español.
- [Risk] Dumps BitePal con content-desc vacíos → Mitigación: verificar por screenshots, no solo por XML.

## Migration Plan

1. Merge solo planning; implementación en `tasks.md`.
2. Rollback: revert por pantalla, cada grupo es independiente.
3. Verificación: `flutter test`, `flutter analyze`, `mise run build:all`, ADB taps vs S11/S12/S14/S16/S17/S35.

## Open Questions

- Ninguna que bloquee specs o tasks.
