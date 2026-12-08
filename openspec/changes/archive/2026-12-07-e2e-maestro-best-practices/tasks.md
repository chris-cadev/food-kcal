# Tasks

## 1. Semántica testeable

- [x] 1.1 Añadir `Semantics(label:)` a terminal widgets y pantallas (`[HOY]/[RETOS]/[STATS]/[+]/[+LOG]/CAL_RESTANTES/[VER_TODO]`) y verificar con dump ADB que el árbol expone texto
- [x] 1.2 Corregir overflow del add-sheet con scroll hasta Escanear y verificar captura `FK_ADD_SHEET` sin franja amarilla

## 2. Flows best-practice

- [x] 2.1 Recablear 3 flows a `tapOn: text` + `extendedWaitUntil` + `assertVisible` (coordenadas solo en shutter documentado) y verificar 3/3 en verde sin screenshots negros
- [x] 2.2 Añadir `clearState: true`, `tags: [smoke]`, junit y `README.md` de corrida, y verificar doble corrida repetible + `flutter analyze` y `flutter test` en verde
