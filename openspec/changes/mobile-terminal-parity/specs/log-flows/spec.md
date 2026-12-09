# Spec Delta

## ADDED Requirements

### Requirement: Plus sheet con cinco destinos

El sistema SHALL mostrar plus sheet con Foto, Texto, Agua, Peso y Entreno desde FAB y [+LOG].

#### Scenario: Abrir desde FAB

- **WHEN** el usuario toca FAB [+]
- **THEN** el sistema abre el sheet con las 5 opciones y Cerrar.

### Requirement: Vista Log con Foto y Texto

El sistema SHALL mostrar vista Registrar con tabs Foto y Texto, mic, recents/saved y cola pending/enriched.

#### Scenario: Captura foto offline

- **WHEN** el usuario captura sin red
- **THEN** el sistema guarda pending con photoPath y createdAt ISO visible en cola.

### Requirement: Sheets de agua peso y hora actualizan HUD

El sistema SHALL ofrecer sheets de agua con presets, peso en kg y hora día/hora/min que actualizan Hoy al guardar.

#### Scenario: Sumar agua +250

- **WHEN** el usuario toca +250 en el sheet
- **THEN** el sistema suma ml, recalcula % y cierra el sheet.
