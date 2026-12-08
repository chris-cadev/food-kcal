# Tasks

## 1. Agents y conexión

- [x] 1.1 Crear `.opencode/agents/flutter.md` con filosofía y patrones 2026 y verificar que existe y enlaza desde `AGENTS.md`
- [x] 1.2 Crear `.opencode/agents/sveltekit.md` con filosofía y patrones 2026 y verificar que existe y enlaza desde `AGENTS.md`
- [x] 1.3 Editar `AGENTS.md` con regla EN-code/ES-UI y cuándo invocar cada agent y verificar lectura sin ambigüedad

## 2. Móvil legible

- [x] 2.1 Reestructurar `apps/mobile/lib` a `core/`, `features/`, `l10n/` con placeholders en inglés y verificar `flutter analyze` sin errores
- [x] 2.2 Fijar base Riverpod 3 + go_router + Drift andamio y verificar `mise run lint:all` en verde

## 3. Web legible

- [x] 3.1 Reestructurar `apps/web/src/routes` con `load` + `remote` + `hooks.server` andamio y verificar `svelte-check` sin errores
- [x] 3.2 Alinear `apps/www` a estático prerenderizado y verificar `mise run build:all` en verde
