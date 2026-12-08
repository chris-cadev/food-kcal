# daily-hud Specification

## Purpose

Pantalla Hoy opción B sin mascota: statusline terminal con HP, banner semanal, calorías, macros y últimos logs visibles al primer scroll.

## Requirements

### Requirement: Statusline con HP y racha
El sistema SHALL mostrar en la cabecera `> FOOD-KCAL`, racha en días y `HP [bloques] n/6` calculado como 4 comidas en objetivo + agua OK + kcal en rango.

#### Scenario: Día parcial
- **WHEN** el usuario lleva 2 comidas en objetivo y agua pendiente con kcal en rango
- **THEN** el HP muestra `3/6` con 3 bloques rellenos

#### Scenario: Sin registros
- **WHEN** no hay logs hoy
- **THEN** el HP muestra `0/6` y el texto `Sin registros hoy`

### Requirement: Banner de resumen semanal
El sistema SHALL mostrar banner `[!] RESUMEN_SEMANAL LISTO nov 30-dic 6 --->` que navega a Stats (cubre S00, S11 historia 7-13 dic + back).

#### Scenario: Apertura de resumen
- **WHEN** el usuario toca el banner
- **THEN** se abre Stats en la semana indicada con botón volver a Hoy

### Requirement: Card de calorías y macros
El sistema SHALL mostrar `CAL_RESTANTES` en grande con botón `[+LOG]` y tres barras `CARB/GRASA/PROT` con `actual/meta g` (cubre S00 1.594, S10 diálogo healthbar, S36 cal, S37 macros).

#### Scenario: Diálogo de detalle
- **WHEN** el usuario toca el valor de calorías restantes
- **THEN** se abre diálogo con explicación del cálculo y botón Entendido

### Requirement: Últimos logs y Ver todo
El sistema SHALL listar los últimos logs con `hora + nombre + kcal` y acción `Ver todo` que abre historial con share (cubre S14: huevo 640kcal, galleta 144kcal).

#### Scenario: Ver todo
- **WHEN** el usuario toca `VER_TODO`
- **THEN** se abre la lista completa del día con opción compartir

### Requirement: Fila agua peso ayuno
El sistema SHALL mostrar resumen `AGUA % + [+250]`, `PESO kg`, `AYUNO prog hora` que abren sus sheets (cubre S20, S21, S38 ayuno Ligero/Clásico).

#### Scenario: Acceso rápido a agua
- **WHEN** el usuario toca `+250` en la fila agua
- **THEN** se suma 250ml sin abrir el sheet completo

### Requirement: Command bar inferior
El sistema SHALL mostrar barra `[HOY][RETOS][STATS] [+]` fija con estado activo cuadrado (cubre S00 tabs, S02, S03).

#### Scenario: Navegación por tabs
- **WHEN** el usuario toca `RETOS`
- **THEN** la vista cambia a Retos y el segmento `RETOS` queda marcado activo
