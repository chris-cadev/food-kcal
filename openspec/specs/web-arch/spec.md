# web-arch Specification

## Purpose

Define la arquitectura legible y local de web/www respetando la filosofía Svelte/SvelteKit, con código en inglés y UI en español.

## Requirements

### Requirement: Estructura por rutas y localidad

El sistema SHALL organizar `apps/web/src/routes` por ruta con `+page.svelte`, `+page.server.ts` y `*.remote.ts` juntos, y `apps/www` estático prerenderizado.

#### Scenario: Localidad de ruta

- **WHEN** se abre `routes/day/`
- **THEN** están juntos page, load y remote sin lógica en `onMount` con fetch suelto

### Requirement: Filosofía Svelte/SvelteKit

El sistema SHALL usar runes (`$state`, `$derived`, `$effect`), `load`/actions con progressive enhancement y validación con schema más auth dentro de la función.

#### Scenario: Server-first

- **WHEN** se carga el visor sin JS
- **THEN** el HTML base con datos del día es legible y luego se mejora con JS

### Requirement: Inglés en código, español en UI

El sistema SHALL usar identificadores y comentarios en inglés y textos visibles en español.

#### Scenario: Idioma separado

- **WHEN** se revisa un componente
- **THEN** no hay variables en español y los textos visibles están en español
