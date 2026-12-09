# Spec Delta

## ADDED Requirements

### Requirement: MIC y foto reales en captura

El sistema SHALL usar dictado real y foto real en la vista Registrar en vez de mocks; sin permiso o sin red SHALL mantener fallback visible y cola intacta.

#### Scenario: MIC llena quick-text

- **WHEN** el usuario dicta con permiso
- **THEN** el sistema llena el quick-text con la transcripción.

#### Scenario: Foto guarda pending real

- **WHEN** el usuario captura con galería o cámara
- **THEN** el sistema guarda pending con photoPath real.
