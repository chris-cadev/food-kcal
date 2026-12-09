# Spec Delta

## ADDED Requirements

### Requirement: Stats semanal completo con gráficas

El sistema SHALL mostrar nav semanal, total + 2x2, punt-line con promedio, macros apiladas x7 y cal-bars con press-and-hold.

#### Scenario: Cambiar de semana

- **WHEN** el usuario toca [<] o [>]
- **THEN** el sistema recalcula total, categorías y punt-line de esa semana.

#### Scenario: Ver detalle por press-and-hold

- **WHEN** el usuario mantiene sobre una barra apilada o de cal
- **THEN** el sistema muestra tooltip con reparto o kcal del día.

### Requirement: Diversidad top10 y peso con skeleton

El sistema SHALL mostrar diversidad top10 con tap a sheet semanal con skeleton 900ms y peso con un punto en D.

#### Scenario: Abrir ingrediente semanal

- **WHEN** el usuario toca un ranking de diversidad
- **THEN** el sistema abre el sheet con skeleton y luego 2 registros demo.
