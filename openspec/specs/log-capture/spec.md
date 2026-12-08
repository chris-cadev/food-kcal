# log-capture Specification

## Purpose

Permite registrar comidas offline desde el móvil (foto o texto) con cola pendiente/enriquecida y deep-links, replicando el Add sheet de BitePal sin gamificación.

## Requirements

### Requirement: Captura por foto con cola offline

El sistema SHALL guardar un `PendingLog` kind photo con status pending al capturar desde `app://log/scan`, visible sin red.

#### Scenario: Foto offline encola

- **WHEN** el usuario captura una foto sin red
- **THEN** el sistema guarda el log pending con photoPath y createdAt ISO

#### Scenario: Enriquecimiento simulado

- **WHEN** el log pending se procesa
- **THEN** el sistema marca status enriched con kcal y macros c/f/p

### Requirement: Captura por texto y búsqueda

El sistema SHALL permitir loguear por texto libre y búsqueda con mic desde `app://log/text`, incluyendo quick-add y modal ingrediente.

#### Scenario: Búsqueda y agregado

- **WHEN** el usuario busca "morrón" y toca agregar con cantidad 1
- **THEN** el sistema crea un PendingLog text con kcal correspondiente

#### Scenario: Modal ingrediente

- **WHEN** el usuario abre un ingrediente
- **THEN** el sistema muestra kcal/C/F/P, selector Piezas/Gramos, stepper y botón Agregar

### Requirement: Deep-links de log

El sistema SHALL exponer `app://log/scan` y `app://log/text` que abren la captura correspondiente.

#### Scenario: Apertura por deep-link

- **WHEN** se invoca `app://log/scan`
- **THEN** el sistema abre la cámara de captura
