# Spec Delta

## Purpose

Enriquece logs con LM Studio local configurado por archivo `.env`.

## ADDED Requirements

### Requirement: Enriquecimiento por .env con fallback mock

El sistema SHALL leer `LM_STUDIO_URL`, `LM_STUDIO_KEY` y `LM_STUDIO_MODEL` desde `apps/mobile/.env` (ignorado en git); sin `.env` o sin red SHALL usar mock local y la cola sigue pending/enriched sin romperse.

#### Scenario: Con LM Studio configurado

- **WHEN** existe `.env` con URL válida y hay red
- **THEN** el sistema envía texto o foto multimodal y aplica kcal y macros devueltas.

#### Scenario: Sin .env

- **WHEN** no existe `.env` o está vacío
- **THEN** el sistema usa mock local y la app funciona offline-first.
