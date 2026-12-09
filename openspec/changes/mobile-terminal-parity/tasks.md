# Tasks

## 1. Hoy + Quemadas + Command bar

- [x] 1.1 Agregar card Quemadas (0 kcal, meta 209, +N) derivada de providers y verificar con `flutter test` de cálculo excedente
- [x] 1.2 Extender `TermCommandBar` a 4 tabs con [_GOALS] y verificar navegación HOY/RETOS/STATS/METAS en `flutter run`
- [x] 1.3 Agregar diálogos Racha grid S12 y Calc detalle y verificar apertura/cierre con Semantics en debug

## 2. Plus sheet y vista Log

- [x] 2.1 Implementar plus sheet S104 (Foto/Texto/Agua/Peso/Entreno) desde FAB y [+LOG] y verificar con tap manual en emulador
- [x] 2.2 Implementar vista Registrar con tabs Foto/Texto, mic, recents/saved y cola pending/enriched y verificar cola offline sin red
- [x] 2.3 Implementar sheets Agua (presets ml) y Peso (kg) que actualizan HUD y verificar `waterPct` y peso en Hoy

## 3. Entreno búsqueda detalle hora

- [x] 3.1 Implementar workout-search S105 (recientes, tasas, vacío + CTA IA) y verificar casos fútbol/caminata/caminata larga
- [x] 3.2 Implementar workout-detail S106 (chips 15/30/60/custom > 0) y time S110 que suma quemadas y verificar +295 kcal fútbol 30 min
- [x] 3.3 Agregar unit test de quemadas (meta 209, +N) y verificar `flutter test` en verde

## 4. Stats completo

- [x] 4.1 Implementar nav semanal + total 2x2 + punt-line con promedio y verificar [<]/[>] recalculan ESTA/SEMANA_PASADA
- [x] 4.2 Implementar macros apiladas x7 y cal-bars con long-press tooltip y verificar tooltips L/M/M/J/V/S/D
- [x] 4.3 Implementar proteínas/fibra, diversidad top10 + ing-week skeleton y peso un punto y verificar skeleton → registros

## 5. Metas tab e integración

- [x] 5.1 Mover Goals a tab con validación 800–6000 cal y 1000–50000 pasos, switch Ligero/Clásico y SeekBar agua y verificar errores y guardado
- [x] 5.2 Correr `mise run lint:all` y `mise run build:all` y verificar cero errores
- [x] 5.3 Correr `mise run e2e:mobile` en físico y verificar humo verde sin reseteo del loop
