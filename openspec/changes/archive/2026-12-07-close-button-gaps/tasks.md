# Tasks

## 1. Home navegable + derivados

- [x] 1.1 Cablear `[VER_TODO]` a `HistoryScreen` con share, `RACHA` a grid S12, `Hoy` a historia S11 con volver, engrane a Goals y `[Entendido]` con pop, y verificar con taps ADB que cada botón navega/cierra
- [x] 1.2 Derivar `1594/macros/HP/agua` de `log_queue` con providers y verificar con `flutter test` que un log de 640kcal baja restantes y recalcula HP

## 2. Sheet de registro real

- [x] 2.1 Hacer `[X]` cierre, `[Borrar todo]` vaciado, mic con fallback y resultados S17 que abren modal, y verificar sin pedir cámara real
- [x] 2.2 Hacer `text_log` + `Mis comidas` funcionales en Scan S16 y Peso/Agua/Entreno/Ayuno con cantidad y `kind` correcto, y verificar que agua 250ml suma en HUD
- [x] 2.3 Pasar modal a español `Piezas/Gramos/Agregar` con bookmark y macros escaladas, y verificar que cantidad 2 duplica kcal antes de guardar

## 3. Progreso real + integración

- [x] 3.1 Derivar retos Diario/Semanal de logs con desglose en `PTS` sin paywall, filas tappables y Semanal de 7 días, y verificar `COMPLETE_` suma puntos
- [x] 3.2 Navegar semanas S42-44 con `[<]/[>]`/`weekly_recap` filtrando por `createdAt`, gráfico L-D por `weekday` y score/macros derivados (vacío sin fijos), y verificar `OVER_` funcional
- [x] 3.3 Persistir goals S35-S41 localmente con validación y `Recalcular` bloqueado, y verificar `VALOR_FUERA_DE_RANGO_` con `0`
- [x] 3.4 Correr `flutter analyze`, `flutter test`, `mise run build:all` y capturas ADB vs S11/S12/S14/S16/S17/S35 en verde

## 4. Reactividad recursiva +LOG

- [x] 4.1 Añadir `addFood` con kcal/macros y cablear modal (cantidad duplica y persiste), y verificar que Huevo x1 baja `rest` 350 en `flutter test`
- [x] 4.2 Hacer workout sumar/restar a `rest`, agua/peso leer providers sin fijos y separar meta-% de ingesta-ml, y verificar que 250ml mueve la barra del HUD
- [x] 4.3 Añadir share en Historial S14 y área de toque con feedback en flechas, y verificar taps ADB sin misses
