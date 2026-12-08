# Tasks

## 1. Loop botones +LOG

- [x] 1.1 Cerrar `[X]`, vaciar `[Borrar todo]` con `Sin recientes_`, mic con fallback y resultados que abren modal, y verificar con taps que no queden muertos
- [x] 1.2 Hacer `text_log` + `Mis comidas` en Scan y Peso/Agua/Entreno/Ayuno con cantidad y `kind` real, y verificar que 250ml suma en HUD con `log saved_`
- [x] 1.3 Añadir `addFood` con kcal/macros escaladas y modal ES con bookmark, y verificar en `flutter test` que Huevo x1 baja `rest` 350

## 2. Loop HUD derivado

- [x] 2.1 Cablear `[VER_TODO]` con share, `RACHA` a grid, `Hoy` a historia con volver, engrane a Goals y `[Entendido]` con pop, y verificar navegación ADB S11/S12/S14
- [x] 2.2 Derivar `rest/macros/HP` sin fijos, workout moviendo `rest` y agua separando meta-% de ingesta-ml, y verificar que un log de 640kcal mueve todo

## 3. Loop progreso + integración

- [x] 3.1 Derivar retos Diario/Semanal 7 días con filas tappables y desglose `PTS` sin paywall, y verificar `COMPLETE_` suma puntos
- [x] 3.2 Filtrar stats por semana con L-D por `weekday` y score derivado sin fijos, y verificar semana vacía en 0
- [x] 3.3 Persistir goals con validación y `Recalcular` bloqueado, y verificar `VALOR_FUERA_DE_RANGO_` con `0`
- [x] 3.4 Correr `flutter analyze`, `flutter test`, `mise run build:all` y ADB vs S11/S12/S14/S16/S17/S35 en verde
