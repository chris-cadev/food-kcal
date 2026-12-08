# stats-history Specification

## Purpose

Estadísticas semanales navegables e historial del día con el mismo lenguaje de bloques del HUD.

## Requirements

### Requirement: Cabecera Stats con navegación de periodo
El sistema SHALL mostrar `> STATS_ [<] ESTA_SEMANA [>]` con acciones prev/next y recap que cambian la semana visible (cubre S03, S42-S44, S12 racha grid al tocar racha).

#### Scenario: Semana anterior
- **WHEN** el usuario toca `[<]`
- **THEN** se cargan los datos de la semana previa manteniendo el mismo layout

### Requirement: Resumen total y 2x2 categorías
El sistema SHALL mostrar `TOTAL n` más celdas `COMIDAS/SNACKS/POSTRES/BEBIDAS` con conteos (cubre S03: 2 total, 1 comida, 1 snack).

#### Scenario: Semana vacía
- **WHEN** no hay datos en la semana
- **THEN** cada celda muestra `0` y el total `0`

### Requirement: Puntuación nutricional triple
El sistema SHALL mostrar `PUNT_PROM / PUNT_MAX / DELTA_SEMANA` (ej 69/87/-19) con gráfico de bloques por día L-D y línea `prom.` (cubre S03).

#### Scenario: Día sin datos
- **WHEN** un día no tiene comidas puntuadas
- **THEN** su columna queda vacía sin romper la línea de promedio

### Requirement: Balance de macros con ticks
El sistema SHALL mostrar `CARB % / GRASA % / PROT %` con barras y marcas de objetivo (cubre S03 43%/41%/16%).

#### Scenario: Exceso de carbohidratos
- **WHEN** el % supera la marca objetivo
- **THEN** la barra marca `OVER_` en magenta sin cambiar el valor
