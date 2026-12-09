# Spec Delta

## Purpose

Permite dictar comidas por micrófono para llenar el log de texto sin escribir.

## ADDED Requirements

### Requirement: Dictado con fallback visible

El sistema SHALL grabar desde el botón MIC, transcribir y llenar el campo de texto rápido; si no hay permiso o red, SHALL mostrar `MIC_NO_DISPONIBLE_`.

#### Scenario: Dictado exitoso

- **WHEN** el usuario toca MIC y dice "Morrón una pieza"
- **THEN** el sistema llena el quick-text con la transcripción lista para ADD.

#### Scenario: Sin permiso

- **WHEN** el sistema no tiene permiso RECORD_AUDIO
- **THEN** el sistema muestra `MIC_NO_DISPONIBLE_` y no graba.
