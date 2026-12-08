# Design

## Context

Ver proposal.md (Why). Estado verificado el 2026-12-08 en Xiaomi 25080RABDG con Maestro 2.13.0: `AndroidDriver.close()` desinstala `dev.mobile.maestro` + `dev.mobile.maestro.test` salvo con `--no-reinstall-driver` (PR #2682); con el flag y driver ausente instala 1 vez (2 prompts HyperOS, con Remember) y no desinstala; con el flag y driver presente salta install/uninstall (3/3 verde, cero prompts, driver sigue instalado). El task actual `e2e:mobile:first` corre plano (sin flag) y por tanto desinstala al cerrar: resetea el loop que dice crear.

## Goals / Non-Goals

**Goals:**
- El setup único deja el driver persistente; todo run posterior en físico es cero taps.
- Regla explícita y conocida por agentes: nunca run plano en físico.

**Non-Goals:**
- No se evita el prompt de HyperOS ante install fresco (imposible sin root: el grant muere con el uninstall).
- No se tocan flows YAML, código Flutter ni CI.

## Decisions

- **`e2e:mobile:first` con flag:** `maestro test --no-reinstall-driver apps/mobile/maestro/00-launch.yaml`. Con driver ausente instala y persiste (setup real); con driver presente es un no-op verde. Alternativa descartada: mantenerlo plano — desinstala al cerrar y anula el loop.
- **Regla de oro documentada (README + AGENTS.md + agentes):** en físico, siempre con flag; un run plano desinstala el driver y obliga a repetir el setup. Alternativa descartada: prohibir runs planos vía wrapper — sobrediseño para un equipo de uno.
- **Físico-primero, emulador fallback:** decisión del proyecto; el emulador `pallets_api36` no necesita setup (sin diálogo MIUI). En emulador el flag es inocuo.
- **Tras upgrade del CLI:** repetir setup (desinstalar driver + run con flag), porque el flag no reinstala por versión y el driver viejo podría desincronizarse.

## Risks / Trade-offs

- [Alguien corre `maestro test` plano en físico] → driver desinstalado, siguiente run pide taps; mitigación: la regla está en README, AGENTS.md y agentes; el recovery es un solo setup.
- [Upgrade de Maestro con driver viejo persistente] → posible incompatibilidad silenciosa; mitigación: nota en README de repetir setup tras upgrade.
- [HyperOS cambia el diálogo] → el setup podría pedir más de 2 taps; mitigación: ninguna técnica disponible, solo documentar.

## Migration Plan

- Editar `mise.toml` (1 task), README, `AGENTS.md`, `tester.md`, `explore.md`; sin rollback especial.
- Verificación: `mise tasks ls` muestra ambos tasks; `pm list packages` confirma driver presente tras run con flag (ya verificado en el experimento, se repite como cierre).

## Open Questions

Ninguna.
