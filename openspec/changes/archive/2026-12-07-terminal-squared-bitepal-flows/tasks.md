# Tasks

## 1. Tokens terminal compartidos

- [x] 1.1 Crear `TerminalTokens` en Flutter (colores, bordes 0, mono) y verificar con `flutter analyze` sin warnings
- [x] 1.2 Espejar vars en `apps/web/src/app.css` y verificar con `pnpm --filter web check` o `svelte-check` en verde
- [x] 1.3 Crear componentes base `TermPanel/TermBar/HpBlocks/TermCommandBar` en Flutter con widget test de bloques 0/6 y 4/6 pasando

## 2. Daily HUD opción B

- [x] 2.1 Implementar statusline + HP derivado (`4 comidas + agua + rango`) con test unitario de cálculo y verificar `HP 4/6` con 4 cuadritos rellenos
- [x] 2.2 Implementar banner semanal + card cal/macros con diálogo healthbar y verificar navegación a Stats y diálogo Entendido en emulador
- [x] 2.3 Implementar lista últimos logs + Ver todo/share y fila agua/peso/ayuno con `+250` funcional y verificar suma visible en HUD

## 3. Log flows (S06/S15-S22)

- [x] 3.1 Implementar add-sheet terminal con 4 filas + 4 acciones y verificar apertura desde `[+LOG]` y `INICIO` de ayuno en dump ADB
- [x] 3.2 Implementar Scan (preview/close/flash/gallery/shutter/text_log/Mis comidas en mock) y Search (EditText+mic+tabs+Borrar+lista morrón/cebolla/ensalada) y verificar enromes de UI sin pedir permisos reales
- [x] 3.3 Implementar modal ingrediente (bookmark, kcal/C/F/P, Piezas/Gramos, -/+, cantidad, Agregar) + sheets agua/peso/entreno y verificar `log saved_` suma kcal en HUD

## 4. Retos sin tienda (S02/S45)

- [x] 4.1 Implementar grupos Diario/Semanal con barras de bloques y 4 retos base y verificar `2/3` renderiza `[████----]` y completa suma puntos
- [x] 4.2 Mostrar `PTS:3025` como contador con desglose sin paywall y verificar que no existe ruta store ni texto USD en `grep -r store apps/`

## 5. Stats + historial (S03/S42-S44/S11/S14)

- [x] 5.1 Implementar cabecera con prev/next + resumen TOTAL y 2x2 + score triple + gráfico bloques L-D y verificar cambio de semana en emulador
- [x] 5.2 Implementar balance macros con ticks + historial Ver todo/share y verificar `OVER_` en magenta al exceder objetivo

## 6. Goals locales (S35-S41)

- [x] 6.1 Implementar edición cal/macros/pasos con validación + switch ayuno Ligero/Clásico + SeekBar agua + picker peso y verificar error `VALOR_FUERA_DE_RANGO_` con `0`
- [x] 6.2 Dejar Quemadas/Modo inteligente solo lectura y `Recalcular` deshabilitado con `NO_DISPONIBLE_EN_v0.x_` y verificar que no altera metas en test

## 7. Integración y evidencia

- [x] 7.1 Correr `mise run build:all` y `mise run lint:all` en verde y capturar screenshots ADB de Hoy/Retos/Stats/Add-sheet para comparar con S00/S02/S03/S06
