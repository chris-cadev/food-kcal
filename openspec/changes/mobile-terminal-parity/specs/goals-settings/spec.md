# Spec Delta

## ADDED Requirements

### Requirement: Metas como tab con validación

El sistema SHALL mostrar Metas como tab con edición de calorías, macros y pasos con validación de rango.

#### Scenario: Calorías fuera de rango

- **WHEN** el usuario guarda calorías < 800 o > 6000
- **THEN** el sistema muestra "VALOR_FUERA_DE_RANGO_" y no guarda.

#### Scenario: Pasos fuera de rango

- **WHEN** el usuario guarda pasos < 1000 o > 50000
- **THEN** el sistema muestra error y no guarda.

### Requirement: Ayuno agua peso y recalcular deshabilitado

El sistema SHALL ofrecer switch ayuno Ligero/Clásico, SeekBar agua, peso kg y Recalcular deshabilitado en v0.x.

#### Scenario: Cambiar modo ayuno

- **WHEN** el usuario elige Clásico
- **THEN** el sistema actualiza HUD a "Clásico 12:30h".
