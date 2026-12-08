# button-gaps-home Specification

## Purpose

El HUD deja de ser vitrina: cada botón navega o muestra datos reales derivados de los logs.

## Requirements

### Requirement: Ver todo con share
El sistema SHALL abrir el Historial al tocar `[VER_TODO]` y ofrecer compartir la lista (S14: huevo 640kcal, galleta 144kcal).

#### Scenario: Abrir historial
- **WHEN** el usuario toca `[VER_TODO]`
- **THEN** se abre `HistoryScreen` con los logs del día y acción compartir.

### Requirement: Racha e Hoy navegables
El sistema SHALL abrir el grid de racha al tocar `RACHA:67` (S12) y la historia 7-13 dic con volver al tocar `Hoy` (S11).

#### Scenario: Ver racha
- **WHEN** el usuario toca la racha
- **THEN** se muestra el grid de racha sin salir del tema terminal.

### Requirement: Ajustes y diálogo cerrables
El sistema SHALL abrir Goals desde el engrane (S35) y cerrar el diálogo de salud con `[Entendido]` (S10).

#### Scenario: Cerrar diálogo
- **WHEN** el usuario toca `[Entendido]`
- **THEN** el diálogo se cierra y vuelve al HUD.

### Requirement: Números derivados sin fijos
El sistema SHALL derivar `rest/macros/HP/agua` de `log_queue` en vez de valores fijos; ninguna barra (`CARB/GRASA/PROT`, agua) SHALL usar constantes y el agua SHALL distinguir meta (Goals %) de ingesta (ml de logs `kind=water`).

#### Scenario: Nuevo log
- **WHEN** se agrega un log de 640kcal
- **THEN** las calorías restantes bajan en 640, las barras de macros se recalculan y el HP se recalcula.
