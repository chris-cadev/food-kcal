# Spec Delta

## Purpose

Guarda fotos reales de platos como pendientes visibles sin red.

## ADDED Requirements

### Requirement: Foto real con cola offline

El sistema SHALL ofrecer galería primero y cámara después, guardar pending con photoPath real y createdAt ISO visible en cola sin red.

#### Scenario: Captura desde galería

- **WHEN** el usuario elige una foto en Foto
- **THEN** el sistema guarda pending con photoPath real y estado pending.

#### Scenario: Sin red

- **WHEN** no hay red tras capturar
- **THEN** el sistema mantiene el pending visible con photoPath local.
