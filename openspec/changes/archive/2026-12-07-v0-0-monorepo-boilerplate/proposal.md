# Proposal

## Why

Necesitamos una base monorepo versionada para la app minimalista personal (log comida + refri + cola offline + LLM) antes de escribir features. Hoy el research vive en `lab/bitepal-screen-tree` sin estructura de producto.

## What Changes

- Crea monorepo en `~/projects/chris-cadev/food-kcal` con:
  - `apps/mobile` — placeholder Flutter (pubspec, README, deep-link routes doc)
  - `apps/web` — placeholder SvelteKit visor (package.json, routes doc)
  - `apps/www` — placeholder Svelte static landing (adapter-static)
  - `docs/` — Diátaxis: `tutorials/`, `how-to/`, `reference/`, `explanation/`, un archivo por framework/decisión (flutter, svelte, backend, auth, tunnel)
  - `mise.toml` — tasks: `dev`, `build`, `test`, `lint` por app
  - `AGENTS.md`, `opencode.json`, `.opencode/agents/` (plan/explore/coder/tester/reviewer)
  - `README.md`, `.gitignore` monorepo
- **BREAKING**: ninguno (repo nuevo).

## Capabilities

### New Capabilities

Ninguna — v0.0 es solo scaffolding/tooling, sin comportamiento de producto.

### Modified Capabilities

Ninguna.

## Impact

- Afecta solo el repo nuevo `food-kcal`. Sin dependencias externas salvo Flutter SDK, Node 20+, mise.
- El resto de lo hablado (offline queue, LLM, auth, fridge sharing, tunnels) va a `docs/` como documentación, no como código en v0.0.
- Se marca `skip_specs: true` en `.openspec.yaml` (tooling puro).
