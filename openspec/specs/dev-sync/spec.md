# dev-sync Specification

## Purpose

El móvil sincroniza solo al abrir cuando hay backend configurado, sin pedir nada al usuario y sin romper el modo local.

## Requirements

### Requirement: Sync automático al abrir con api configurada
El sistema SHALL intentar una ronda de sync al abrir la app cuando `API_BASE_URL` está configurado y hay logs con `dirty=true`.

#### Scenario: Apertura con api y red
- **WHEN** la app abre con api configurada y logs pendientes
- **THEN** los logs se confirman como `enriched_by_server` con `kcal/macros` del servidor sin acción del usuario.

#### Scenario: Apertura sin api o sin red
- **WHEN** la app abre sin `API_BASE_URL` o sin conexión
- **THEN** no se intenta red, la UI muestra los logs locales y `log saved_` sigue inmediato.

### Requirement: Fallo silencioso sin pérdida
El sistema SHALL tratar un sync fallido como reintento pendiente: mismo `id`, `retryCount + 1`, sin mensajes de error que bloqueen la UI.

#### Scenario: Api caída al abrir
- **WHEN** el sync inicial falla
- **THEN** la app abre normal, el log conserva su `id` y el próximo arranque reintenta con backoff.
