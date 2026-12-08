# home-today Specification

## Purpose

Muestra lo registrado hoy en el móvil y en el visor web para consulta rápida, incluyendo en el súper con 4G.

## Requirements

### Requirement: Lista Hoy en móvil

El sistema SHALL mostrar la lista del día con nombre, kcal y estado pending/enriched, con acción Ver todo.

#### Scenario: Ver lista del día

- **WHEN** el usuario abre Home
- **THEN** el sistema muestra los logs de hoy ordenados por createdAt descendente

#### Scenario: Ver todo

- **WHEN** el usuario toca Ver todo
- **THEN** el sistema muestra el historial con share disponible

### Requirement: Visor día en web

El sistema SHALL mostrar en SvelteKit la lista del día en modo lectura con kcal y macros cuando estén enriquecidos.

#### Scenario: Visor abre rápido

- **WHEN** un conocido abre el visor
- **THEN** el sistema muestra la lista del día sin requerir login en v0.2
