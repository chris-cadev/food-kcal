# AGENTS.md — food-kcal

Monorepo: `apps/mobile` Flutter + `apps/web` SvelteKit + `apps/www` Svelte static + `docs/` Diátaxis. Runner: mise tasks. Idioma: es. OpenSpec spec-driven en `openspec/`.

## Convenciones

- Todo cambio pasa por OpenSpec: propose → apply → archive. No codificar sin proposal aprobada.
- Idioma: código y comentarios en inglés; español solo en strings visibles al usuario (`apps/mobile/lib/l10n/`, textos Svelte).
- Filosofías: invoca `flutter` antes de tocar `apps/mobile`, `sveltekit` antes de `apps/web|www`. `coder` implementa, `reviewer` verifica EN-code/ES-UI, `tester` corre builds.
- Evidencia antes que síntesis: cada afirmación sobre móvil cita `adb`/dumps; sobre web cita build/check.
- v0.x: sin compras reales, sin `Recalcular plan` en físico. Lo destructivo va al emulador `pallets_api36`.
- e2e Maestro: loop diario en emulador `pallets_api36`; físico solo validación final con `mise run e2e:mobile` (cero taps tras `mise run e2e:mobile:first`).
- Una rama por change `openspec/changes/<nombre>`.

## Comandos

- `mise run dev:mobile|dev:web|dev:www` — dev por app
- `mise run e2e:mobile` — smoke pack Maestro sin fricción (primera vez: `mise run e2e:mobile:first`)
- `mise run build:all` / `mise run lint:all` — verificación monorepo
- `openspec list --json` — changes activos
