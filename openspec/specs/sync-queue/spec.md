# sync-queue Specification

## Purpose

Permite registrar sin conexión y sincronizar después sin perder datos ni duplicar logs entre dispositivos.

## Requirements

### Requirement: Cola local con estados sincronizables
El sistema SHALL guardar cada log con `updatedAt` UTC, `dirty`, `retryCount` y `serverId`, y transicionar `pending -> queued_for_sync -> enriched_by_server`.

#### Scenario: Registro sin red
- **WHEN** el usuario agrega texto sin conexión
- **THEN** el log queda en `queued_for_sync` con `dirty=true` y la UI muestra `log saved_`.

#### Scenario: Reintento con backoff
- **WHEN** el envío falla
- **THEN** el sistema incrementa `retryCount` y reintenta con espera creciente sin duplicar el `id`.

### Requirement: Migración UTC sin pérdida
El sistema SHALL migrar Drift v1 a v2 convirtiendo `createdAt` local a UTC y preservando todos los registros.

#### Scenario: Apertura tras actualizar
- **WHEN** un teléfono con v1 abre la v2
- **THEN** todos los logs previos siguen visibles con fecha UTC equivalente.
