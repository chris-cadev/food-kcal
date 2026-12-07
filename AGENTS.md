# AGENTS.md — food-kcal

Monorepo: `apps/mobile` Flutter + `apps/web` SvelteKit + `apps/www` Svelte static + `docs/` Diátaxis. Runner: mise tasks. Idioma: es. OpenSpec spec-driven en `openspec/`.

## Convenciones

- Todo cambio pasa por OpenSpec: propose → apply → archive. No codificar sin proposal aprobada.
- Evidencia antes que síntesis: cada afirmación sobre móvil cita `adb`/dumps; sobre web cita build/check.
- v0.x: sin compras reales, sin `Recalcular plan` en físico. Lo destructivo va al emulador `pallets_api36`.
- Una rama por change `openspec/changes/<nombre>`.

## Comandos

- `mise run dev:mobile|dev:web|dev:www` — dev por app
- `mise run build:all` / `mise run lint:all` — verificación monorepo
- `openspec list --json` — changes activos
