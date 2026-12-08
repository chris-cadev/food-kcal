# reactive-hud Specification

## Purpose

El HUD deja de mentir: navega a donde dice y muestra números derivados de los logs.

## Requirements

### Requirement: Navegación con retorno y share
El sistema SHALL abrir Historial con share al tocar `[VER_TODO]` S14, grid de racha al tocar `RACHA` S12, historia 7-13 dic con volver al tocar `Hoy` S11, Goals desde el engrane S35 y cerrar con `[Entendido]` S10.

#### Scenario: Abrir historial
- **WHEN** el usuario toca `[VER_TODO]`
- **THEN** se abre el historial del día con acción compartir.

#### Scenario: Cerrar diálogo
- **WHEN** el usuario toca `[Entendido]`
- **THEN** el diálogo se cierra y vuelve al HUD.

### Requirement: Números derivados sin fijos
El sistema SHALL derivar `rest/macros/HP/agua` de `log_queue`; ninguna barra SHALL usar constantes y el agua SHALL distinguir meta (Goals %) de ingesta (ml de `kind=water`); workout SHALL mover `rest`.

#### Scenario: Nuevo log de 640kcal
- **WHEN** se agrega un log de 640kcal
- **THEN** restantes bajan en 640, macros y HP se recalculan.
