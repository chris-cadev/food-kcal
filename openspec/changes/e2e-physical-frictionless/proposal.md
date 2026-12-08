# Proposal

## Why

El experimento en el Xiaomi físico confirmó el loop sin fricción: un run con `--no-reinstall-driver` deja el driver persistente y los siguientes runs pasan con cero prompts (3/3 en 44s verificado). Pero lo documentado hoy es falso o incompleto: `e2e:mobile:first` corre sin flag (instala y desinstala al cerrar, reseteando el loop) y los docs prometen "cero taps" sin la regla que lo sostiene. Hay que persistir el comportamiento verificado.

## What Changes

- Corregir `e2e:mobile:first` para que use `--no-reinstall-driver` (setup único: 2 taps con Remember, driver queda persistente) en vez del run plano actual que desinstala al cerrar.
- Documentar en `apps/mobile/maestro/README.md` el ciclo de vida verificado: setup único, regla de oro (nunca `maestro test` plano en físico), y qué hacer tras actualizar el CLI de Maestro.
- Actualizar `AGENTS.md` a físico-primero (decisión del proyecto): e2e siempre con flag en físico, emulador `pallets_api36` como fallback.
- Actualizar `.opencode/agents/tester.md` y `explore.md` con la misma regla.

## Capabilities

### New Capabilities

Ninguna (tooling y docs, sin cambio de comportamiento del sistema).

### Modified Capabilities

Ninguna (el spec `e2e-maestro` exige corridas repetibles y eso no cambia; solo se fija cómo invocarlas en físico HyperOS).

## Impact

- Afecta `mise.toml` (un task), `apps/mobile/maestro/README.md`, `AGENTS.md`, `.opencode/agents/tester.md`, `.opencode/agents/explore.md`.
- Sin cambios en `apps/mobile/lib/`, flows YAML ni backend.
- Riesgo: tras un upgrade del CLI de Maestro el driver persistente puede desincronizarse; el README documenta repetir el setup.
