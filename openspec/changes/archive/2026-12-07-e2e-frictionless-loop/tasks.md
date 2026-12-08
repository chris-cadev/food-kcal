# Tasks

## 1. Task mise sin fricción

- [x] 1.1 Añadir task `e2e:mobile` (`maestro test --no-reinstall-driver apps/mobile/maestro/`) y `e2e:mobile:first` (primera corrida con reinstall) en `mise.toml`, y verificar con `mise run e2e:mobile --help`-equivalente o `mise tasks ls` que ambos tasks aparecen
- [x] 1.2 Actualizar `apps/mobile/maestro/README.md` con primera corrida vs siguientes + nota de reinstalación si el driver se corrompe, y verificar que el comando documentado coincide con `mise.toml`

## 2. Regla y agentes

- [x] 2.1 Añadir a `AGENTS.md` la regla emulador-default (`pallets_api36` loop diario, físico solo validación) + el comando `mise run e2e:mobile`, y verificar que la sección Comandos lo lista
- [x] 2.2 Actualizar `.opencode/agents/tester.md` y `.opencode/agents/explore.md` con el comando sin fricción y la regla emulador-vs-físico, y verificar que `coder`/`reviewer`/`plan` quedan intactos

## 3. Verificación integrada

- [ ] 3.1 Correr doble corrida e2e (emulador o físico según disponibilidad) mostrando cero taps en la segunda, y verificar `mise run lint:all` en verde
