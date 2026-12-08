# Proposal

## Why

Varios botones de la app terminal no hacen nada al tocarlos aunque BitePal sí navega o guarda desde esos puntos (S00/S06/S02/S03/S04). Cerrar esos gaps evita una UI que promete y no cumple y deja la app lista para el backend sin retrabajo.

## What Changes

- Home: `[VER_TODO]` abre Historial con share (S14), `RACHA:67` abre grid de racha (S12), `Hoy` abre historia 7-13 dic con volver (S11), engrane abre Goals (S35), `[Entendido]` cierra el diálogo de salud (S10), números `1594/macros/HP/agua` se derivan de `log_queue` en vez de fijos.
- LogSheet: `[X]` cierra, `[Borrar todo]` vacía recientes, mic con `RECORD_AUDIO` + fallback texto, items de Buscar abren modal (S17), `text_log` y `Mis comidas` funcionan en Scan (S16), Peso/Agua/Entreno/Ayuno piden cantidad real y guardan con `kind` correcto.
- IngredientModal en español (S18/S19): `Piezas/Gramos`, `Agregar`, bookmark funcional, macros según cantidad.
- Challenges (S02/S45): `PTS:3025` abre desglose sin paywall, filas muestran progreso real derivado de logs.
- Stats (S03/S42-44): `[<]/[>]` y `weekly_recap` navegan semanas con datos reales, gráfico L-D y `OVER_` funcionales.
- Goals (S35-S41): Cal/Macros/Pasos con `Guardar/Actualizar` persistente local, Switch ayuno + Ligero/Clásico, SeekBar agua + Guardar, picker peso + Guardar. `Recalcular plan` sigue bloqueado en v0.x físico.

## Capabilities

### New Capabilities

- `button-gaps-home`: navegación y datos reales del HUD (Ver todo/share, racha, Hoy/historia, settings, Entendido, derivados).
- `button-gaps-log`: cierre real del sheet de registro (X, Borrar, mic, buscar, scan, cantidades, modal ES).
- `button-gaps-progress`: progreso real en retos/stats/goals derivado de logs con persistencia local.

### Modified Capabilities

- Ninguna (specs/ está vacío; no se modifica tienda/tamagochi porque están fuera por decisión).

## Impact

- Afecta `apps/mobile/lib/features/home/home_screen.dart`, `features/log/log_sheet.dart`, `features/log/ingredient_modal.dart`, `features/challenges/*`, `features/stats/*`, `features/goals/*`, `l10n/app_strings.dart`.
- Sin cambios visuales terminal ni backend; verificación con `flutter test`, `flutter analyze` y dumps ADB contra S11/S12/S14/S16/S17/S35.
