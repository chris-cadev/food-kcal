# Tasks

## 1. Task de setup corregido

- [x] 1.1 Cambiar `e2e:mobile:first` a `maestro test --no-reinstall-driver apps/mobile/maestro/00-launch.yaml` con descripción de setup único (2 taps con Remember, driver persistente), y verificar con `mise tasks ls` que ambos tasks existen
- [x] 1.2 Reescribir la sección Correr de `apps/mobile/maestro/README.md` con setup único, regla de oro (nunca run plano en físico) y nota post-upgrade del CLI, y verificar que los comandos documentados coinciden con `mise.toml`

## 2. Regla físico-primero en agentes

- [x] 2.1 Actualizar `AGENTS.md` (físico-primero con flag siempre; emulador `pallets_api36` fallback) + comando en sección Comandos, y verificar que la sección Comandos lista `e2e:mobile` y `e2e:mobile:first`
- [x] 2.2 Actualizar `.opencode/agents/tester.md` y `.opencode/agents/explore.md` con la regla (siempre con flag en físico, setup único, fallback emulador), y verificar que `coder`/`reviewer`/`plan` quedan intactos

## 3. Verificación de cierre

- [x] 3.1 Correr `mise run e2e:mobile` (driver ya persistente) y verificar 3/3 verde con `pm list packages` mostrando el driver aún instalado, más `mise run lint:all` en verde
