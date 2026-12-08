# Design

## Context

Ver proposal.md (Why). Estado verificado en esta máquina: `maestro test --help` (2.13.0) soporta `--[no-]reinstall-driver`; `food_kcal_mobile` ya está instalada en el Xiaomi 25080RABDG y el driver de Maestro está ausente tras cada run (se instala y desinstala por corrida). Los flows usan `launchApp: clearState: true`, que hace `pm clear`, no reinstala la app. El prompt de "Instalar" es del driver en MIUI/HyperOS, no del APK. `openspec/specs/` está vacío; no hay requisitos que cambiar.

## Goals / Non-Goals

**Goals:**
- Una sola orden memorizable para e2e sin taps tras la primera corrida.
- Primera corrida documentada (un tap) y siguientes sin fricción.
- Agentes (`tester`, `explore`) y `AGENTS.md` conocen la regla emulador-vs-físico.

**Non-Goals:**
- No se tocan flows YAML ni código Flutter.
- No se automatiza el tap de HyperOS (sin root / sin cuenta Mi obligatoria).
- No se cambia CI ni firmas de release.

## Decisions

- **Task `mise run e2e:mobile` = `maestro test --no-reinstall-driver apps/mobile/maestro/`:** reutiliza el driver instalado. Alternativa descartada: pedir el ajuste `Instalar vía USB` en HyperOS como requisito — exige cuenta Mi y es frágil ante updates; queda solo como nota opcional en el README.
- **Primera corrida con reinstall explícito:** `maestro test apps/mobile/maestro/00-launch.yaml` (instala driver, un tap). Alternativa descartada: `--no-reinstall-driver` desde cero — falla si el driver no existe.
- **Regla emulador-default:** loop diario en `pallets_api36` (sin diálogo MIUI, coherente con `AGENTS.md`: lo destructivo va al emulador); físico solo validación final. Alternativa descartada: físico como default — mantiene la fricción.
- **Alcance de agentes:** solo `tester.md` y `explore.md` aprenden el comando; `coder`/`reviewer`/`plan` no corren e2e y no se tocan. `AGENTS.md` gana una línea de regla + el comando en la sección Comandos.

## Risks / Trade-offs

- [Driver corrupto o desactualizado] → correr una vez sin el flag para reinstalarlo; documentarlo en el README.
- [Nuevo dispositivo sin driver] → la primera corrida pide el tap; el README lo anticipa.
- [`mise.toml` crece un task más] → se acepta; es el punto de entrada único y evita memorizar flags.

## Migration Plan

- Añadir el task, actualizar README, `AGENTS.md` y los dos agentes en el mismo change; sin rollback especial (borrar el task revierte).
- Verificación: `mise run e2e:mobile --help`-equivalente en seco + una doble corrida (físico o emulador según disponibilidad) mostrando cero taps en la segunda.

## Open Questions

Ninguna que cambie el enfoque; el ajuste opcional de HyperOS (`verifier_verify_adb_installs`) queda como nota sin verificar porque MIUI no siempre lo respeta.
