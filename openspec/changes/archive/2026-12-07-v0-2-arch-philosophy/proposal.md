# Proposal

## Why

Los placeholders actuales no reflejan la filosofía de Dart/Flutter ni Svelte/SvelteKit y mezclan idiomas. Sin una base legible y local, cada feature costará el doble.

## What Changes

- Reestructura `apps/mobile` a feature-first (`features/log`, `features/home`, `core/`, `l10n/`) con Riverpod 3 + go_router + Drift como base, placeholders en inglés y strings UI en español.
- Reestructura `apps/web` y `apps/www` a rutas por archivo con runes, `load` + remote validados, `hooks.server` y adapters correctos.
- Documenta filosofías en `.opencode/agents/flutter.md` y `.opencode/agents/sveltekit.md`, conectados desde `AGENTS.md` con regla EN-code/ES-UI.
- **BREAKING**: mueve archivos placeholder y cambia scripts `check/build` a tooling real (`flutter analyze`, `svelte-check`, `vite build`).

## Capabilities

### New Capabilities

- `mobile-arch`: estructura, filosofía Dart/Flutter y regla de idioma en móvil.
- `web-arch`: estructura, filosofía Svelte/SvelteKit y regla de idioma en web/www.

### Modified Capabilities

Ninguna.

## Impact

- Afecta `apps/mobile`, `apps/web`, `apps/www`, `.opencode/agents/`, `AGENTS.md`, `docs/tutorials/setup.md`.
- Sin cambios de producto (sin cámara, cola ni backend reales). Prepara `v0-3-log-core` (renombrado desde `v0-2-log-core`).
