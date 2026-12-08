# Design

## Context

Ver `proposal.md` — Why. Estado v0.0: `mise.toml` con 5 tasks que delegan a `npm run` por app; `apps/web` y `apps/www` sin workspaces ni lockfiles versionados; `docs/tutorials/setup.md` documenta npm.

## Goals / Non-Goals

Goals: un `pnpm install` en raíz instala web+www; `turbo run build/lint` con caché local y paralelismo; mise conserva toolchains y wrappers.
Non-Goals: migrar runtime a Bun/Deno; remote cache; tocar `apps/mobile`.

## Decisions

- **pnpm 10 workspaces** (over npm/bun/yarn/deno): store global (50-70% menos disco), estricto, `pnpm-workspace.yaml` de primera clase, SvelteKit full en tablas 2026, lock único estable cross-OS. Bun descartado por bordes SvelteKit (hoisting #4174, adapter Origin en prod) y `bun-workspaces` descontinuado; yarn PnP pide `nodeLinker: node-modules` con Vite (renuncia a su ventaja); npm más lento sin store; deno fricción extra con ecosistema Svelte.
- **Turborepo** (over solo-mise/Nx): DAG + caché + `affected` para 3 apps; Nx enterprise-pesado para 1 dev. mise conserva `mise.toml` como dueño de versiones (node/pnpm) y comandos cortos que llaman a `turbo run`.
- **Sin remote cache**: caché local `.turbo/` basta para 1 dev selfhost; evita cuenta Vercel y secretos.
- **Lockfile único**: `pnpm-lock.yaml` en raíz versionado; `npm`/`bun`/`yarn` lockfiles prohibidos vía `.gitignore` + docs.

## Risks / Trade-offs

- [Requiere pnpm instalado] → Mitigación: `mise use pnpm@10` + doc en setup; fallback corepack.
- [Turbo suma config] → Mitigación: `turbo.json` mínimo (3 pipelines + flutter como tarea manual futura).
- [Mezcla mise+turbo confunde] → Mitigación: regla en AGENTS — mise para `dev:*`, turbo para `build/lint/check`.

## Migration Plan

1. Crear workspaces + turbo en rama del change, `pnpm install`, verificar `mise run build:all` verde.
2. Rollback: borrar `pnpm-workspace.yaml`/`turbo.json`/`pnpm-lock.yaml`, volver a `npm run` (v0.0 taggeado).

## Open Questions

Ninguna que cambie enfoque o tasks.
