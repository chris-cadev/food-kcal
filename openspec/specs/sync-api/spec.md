# sync-api Specification

## Purpose

Provee el backend mínimo en Go para recibir lotes, servir cambios incrementales y enriquecer con macros.

## Requirements

### Requirement: Ingesta por lotes idempotente
El sistema SHALL exponer `POST /v1/logs/batch` con `deviceId` que acepta lotes y devuelve `serverId` por `clientId` sin crear duplicados ante reintentos.

#### Scenario: Reenvío del mismo lote
- **WHEN** el móvil reenvía un lote ya recibido
- **THEN** el servidor responde los mismos `serverId` sin insertar filas nuevas.

#### Scenario: Lote inválido
- **WHEN** falta `deviceId` o un `id` es vacío
- **THEN** el servidor responde 400 con detalle por entrada y no persiste nada parcial.

### Requirement: Lectura incremental y enrich
El sistema SHALL exponer `GET /v1/logs?since=` con `updatedAt` UTC y `POST /v1/enrich` que devuelve `kcal/macros` y marca el log como enriquecido.

#### Scenario: Sincronización web
- **WHEN** la web pide cambios desde `since`
- **THEN** recibe solo logs nuevos o actualizados con su `serverId` y `updatedAt`.

#### Scenario: Enrich stub
- **WHEN** se pide enrich de un log existente
- **THEN** el servidor responde macros y deja hook para LLM sin exponer claves al cliente.
