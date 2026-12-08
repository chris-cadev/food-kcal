# Proposal

## Why

Cada corrida de Maestro en el físico Xiaomi pide un tap manual de "Instalar" para el driver (`dev.mobile.maestro.test`), lo que rompe el loop de desarrollo. Se necesita una corrida e2e sin fricción documentada y conocida por los agentes.

## What Changes

- Task mise `e2e:mobile` que corre el smoke pack con `--no-reinstall-driver` (reutiliza el driver ya instalado, cero taps tras la primera corrida).
- Documentación de primera corrida (con reinstall, un solo tap) y corridas siguientes (sin taps) en `apps/mobile/maestro/README.md`.
- Regla en `AGENTS.md`: loop diario en emulador `pallets_api36`; físico solo para validación final.
- Conocimiento en agentes `.opencode/agents/`: `tester.md` y `explore.md` conocen el comando sin fricción y la regla emulador-vs-físico.

## Capabilities

### New Capabilities

Ninguna (tooling y docs, sin cambio de comportamiento del sistema).

### Modified Capabilities

Ninguna (`openspec/specs/` está vacío; no cambian requisitos de negocio ni de backend).

## Impact

- Afecta `mise.toml` (nuevo task), `apps/mobile/maestro/README.md`, `AGENTS.md`, `.opencode/agents/tester.md`, `.opencode/agents/explore.md`.
- Sin cambios en `apps/mobile/lib/`, backend ni flows YAML existentes.
- Riesgo bajo: si el driver se corrompe, se corre una vez sin el flag para reinstalarlo.
