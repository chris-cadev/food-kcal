# Proposal

## Why

BitePal valida una arquitectura de información densa (Home + retos + stats + goals + add-sheet) probada en 49 capturas, pero su piel redondeada/pastel no encaja con food-kcal. Necesitamos copiar solo el layout y re-skin a terminal cuadrada neón estilo cyberpunk, sin tamagochi ni tienda, para avanzar en v0.x sin deuda visual.

## What Changes

- Tema terminal cuadrado neón en mobile (Flutter) y web (SvelteKit): radio 0, bordes 1-2px, fondo oscuro, mono para números, glow solo en CTAs.
- Home opción B (sin hero mascota): statusline `> FOOD-KCAL + racha + HP bloques`, banner semanal, card cal restantes + macros con barras de bloques, lista últimos logs, fila agua/peso/ayuno, command bar inferior.
- HP con cuadritos rellenos (6 bloques, sin emojis): `4 comidas en objetivo + agua OK + kcal en rango`. Lectura accesible `HP 4/6`.
- Add-sheet oscuro terminal 1:1 con BitePal: filas Entrenamiento/Peso/Agua/Ayuno + acciones Ingresar/Describir/Buscar/Escanear, modales ingrediente, cámara, búsqueda con mic, agua/peso/workout/inicio.
- Retos Diario/Semanal con puntos (sin canje, sin USD): iconos `[!]` cuadrados, barras `[████--]`, recompensas solo puntos/streak.
- Stats + historial: header con nav periodo, resumen 2x2 + score triple + gráfico bloques, balance macros con ticks, lista Ver todo + share.
- Goals/ajustes: calorías, macros, ayuno (switch + Ligero/Clásico), agua (SeekBar), peso (picker), pasos, quemadas, modo inteligente. Solo lectura/ajuste local, sin recalcular plan en físico.
- **BREAKING**: se elimina cualquier referencia a tamagochi/Chita, tienda (backgrounds/hat/glasses/collar/fur), BiteCoins comprables y paywall USD. Puntos quedan como contador interno sin compra.
- No incluye: compras reales, `Recalcular plan` en físico, mic/cámara reales más allá de UI (se mockean en v0.x).

## Capabilities

### New Capabilities

- `terminal-theme`: tokens y reglas visuales cuadradas neón compartidas (colores, bordes, tipografías, barras de bloques, estados HP/low/full).
- `daily-hud`: Home opción B con statusline, HP, banner semanal, kcal/macros, últimos logs, agua/peso/ayuno y command bar.
- `log-flows`: add-sheet completo y sus subflujos (scan/search/describe/quickadd/water/weight/workout + modales + cámara).
- `challenges`: retos Diario/Semanal con progreso y puntos sin tienda.
- `stats-history`: estadísticas semanales con navegación de periodo, puntuación, macros e historial.
- `goals-settings`: metas y ajustes locales (cal/macros/ayuno/agua/peso/pasos).

### Modified Capabilities

- Ninguna (specs/ está vacío, todo es nuevo).

## Impact

- Afecta `apps/mobile/lib/core/theme/app_theme.dart`, `features/home/home_screen.dart`, `features/log/*`, nuevas features `challenges/stats/goals`, y `apps/web/src/routes/*` + CSS vars.
- Sin cambios de API/DB salvo columnas ya previstas en `log_queue`; puntos/HP son derivados locales.
- Riesgo: frialdad sin mascota; se mitiga con microcopy terminal en español y HP visible siempre.
