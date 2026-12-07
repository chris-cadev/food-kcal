# Proposal

## Why

v0.0 dejó `apps/web` y `apps/www` con `npm run` sueltos, sin workspaces ni caché entre apps. Cada `build:all`/`lint:all` corre todo aunque nada haya cambiado. Para 1 dev con 3 apps necesitamos installs rápidos, store compartido y pipelines con caché local.

## What Changes

- Migra `apps/web` + `apps/www` a **pnpm workspaces** (`pnpm-workspace.yaml` raíz, `workspace:` donde aplique, lock único `pnpm-lock.yaml`).
- Agrega **Turborepo** (`turbo.json` con pipelines `build/lint/check/dev`, caché local; sin remote cache).
- Adelgaza `mise.toml`: mise sigue como dueño de toolchains (node/pnpm vía backend) y wrappers (`mise run build:all` → `turbo run build`).
- Actualiza `docs/tutorials/setup.md` (pnpm vía mise/corepack, `pnpm install`, `turbo`).
- Actualiza `.gitignore` (pnpm store, `.turbo`).
- **BREAKING**: `npm install` / `npm run` dejan de ser el flujo en web/www; el flujo pasa a `pnpm install` + `mise run`/`turbo`.

## Capabilities

### New Capabilities

Ninguna — cambio de tooling, sin comportamiento de producto.

### Modified Capabilities

Ninguna.

## Impact

- Solo tooling JS (`apps/web`, `apps/www`, raíz). `apps/mobile` (Flutter) intacto salvo documentar que turbo también puede orquestar `flutter analyze` después.
- Requiere pnpm 10 (vía `mise use pnpm` o corepack) y turbo instalado una vez.
- Se marca `skip_specs: true` en `.openspec.yaml`.
