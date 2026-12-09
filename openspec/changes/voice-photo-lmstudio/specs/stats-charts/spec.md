# Spec Delta

## Purpose

Completa las gráficas de Stats que quedaron parciales tras el parity.

## ADDED Requirements

### Requirement: Macros apiladas y cal-bars con tooltip

El sistema SHALL mostrar 7 barras apiladas C/G/P y 7 cal-bars L–D con tooltip por long-press que indica reparto o kcal del día.

#### Scenario: Long-press en barra

- **WHEN** el usuario mantiene una barra apilada o calórica
- **THEN** el sistema muestra tooltip con reparto o kcal de ese día.

### Requirement: Paneles vacíos y auditoría neón

El sistema SHALL mostrar ayuno/agua vacías con ejes y mantener radio 0, dim `#A9B6C2` y glow solo en primaria según el `index.html` de referencia.

#### Scenario: Semana sin ayuno

- **WHEN** no hay ayuno ni agua esa semana
- **THEN** el sistema muestra gráficas vacías con ejes y leyenda.
