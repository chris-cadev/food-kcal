# mobile-arch Specification

## Purpose

Define la arquitectura legible y local del móvil respetando la filosofía Dart/Flutter, con código en inglés y UI en español.

## Requirements

### Requirement: Estructura feature-first y legible

El sistema SHALL organizar `apps/mobile/lib` por feature con localidad (UI, providers y data juntos) y `core/` compartido.

#### Scenario: Localidad de feature

- **WHEN** se abre `features/log/`
- **THEN** están juntos widgets, providers y repositorio sin imports cruzados entre features salvo vía `core/`

### Requirement: Filosofía Dart/Flutter

El sistema SHALL usar UI declarativa con widgets pequeños compuestos e inmutables, Riverpod 3 como DI/cache y go_router declarativo.

#### Scenario: Estado reactivo

- **WHEN** cambia el estado del log
- **THEN** la UI se reconstruye desde providers sin `setState` disperso ni `!` injustificado

### Requirement: Inglés en código, español en UI

El sistema SHALL usar identificadores y comentarios en inglés y strings visibles en español vía `l10n/`.

#### Scenario: Idioma separado

- **WHEN** se revisa un widget
- **THEN** no hay literales españoles hardcodeados fuera de `l10n/` y los nombres de clases son inglés
