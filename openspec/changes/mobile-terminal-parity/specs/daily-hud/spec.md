# Spec Delta

## ADDED Requirements

### Requirement: Card Quemadas con meta y excedente

El sistema SHALL mostrar en Hoy la card Quemadas con kcal, minutos, estado y pastilla de meta 209 kcal.

#### Scenario: Sin entreno

- **WHEN** no hay entrenos hoy
- **THEN** el sistema muestra "0 kcal · 0m · Sin entreno hoy".

#### Scenario: Excedente suma a restantes

- **WHEN** las quemadas superan 209 kcal
- **THEN** el sistema muestra "+N" y suma el excedente a Cal restantes.

### Requirement: Command bar con Metas como tab

El sistema SHALL mostrar barra `[HOY][RETOS][STATS][_GOALS]` + FAB con activo cuadrado y glow solo en FAB.

#### Scenario: Navegar a Metas por tab

- **WHEN** el usuario toca [_GOALS]
- **THEN** el sistema muestra Metas sin push de engrane.
