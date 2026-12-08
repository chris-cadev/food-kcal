# Proposal

## Why

Al picar `+LOG` y sus flechas la app guarda pero el HUD no se mueve: los logs de comida quedan con `kcal=null/0`, las barras siguen fijas y varios botones no tienen feedback. Hay que cerrar el loop de reactividad para que cada interacción actualice el estado visible.

## What Changes

- Loop 1 Botones muertos: `[X]` cierra, `[Borrar todo]` vacía y muestra `Sin recientes_`, mic con fallback `MIC_NO_DISPONIBLE_`, resultados S17 abren modal, `text_log`/`Mis comidas` S16 funcionales, `[Entendido]` cierra.
- Loop 2 Guardar real: `addFood` con kcal/macros escaladas por cantidad, `kind` real `food/water/weight/workout/fasting`, Peso/Agua/Entreno/Ayuno con cantidad y feedback `log saved_`.
- Loop 3 Derivados: `rest/macros/HP/agua` desde `log_queue`, barras sin fijos, agua separa meta-% de ingesta-ml, workout mueve `rest`, historial con share S14, racha S12, Hoy S11, engrane a Goals.
- Loop 4 Progreso: retos Diario/Semanal derivados con filas tappables y Semanal 7 días, stats filtra por semana con gráfico por `weekday` y score derivado, goals persisten con validación y `Recalcular` bloqueado.

## Capabilities

### New Capabilities

- `reactive-log`: sheet +LOG y modal con guardado real y feedback.
- `reactive-hud`: HUD derivado sin valores fijos y navegación con share/racha/historia.
- `reactive-progress`: retos/stats/goals derivados con persistencia local.

### Modified Capabilities

- Ninguna (specs/ está vacío; sustituye y amplía `close-button-gaps` sin tocar tienda/tamagochi ni backend).

## Impact

- Afecta `apps/mobile/lib/features/log/*`, `features/home/*`, `features/challenges/*`, `features/stats/*`, `features/goals/*`, `l10n/app_strings.dart`.
- Sin cambios visuales terminal ni backend; verificación con `flutter test`, `flutter analyze` y ADB contra S11/S12/S14/S16/S17/S35.
