# AGENTS.md — food-kcal

Monorepo: `apps/mobile` Flutter + `apps/web` SvelteKit + `apps/www` Svelte static + `docs/` Diátaxis. Runner: mise tasks. Idioma: es. OpenSpec spec-driven en `openspec/`.

## Convenciones

- Todo cambio pasa por OpenSpec: propose → apply → archive. No codificar sin proposal aprobada.
- Idioma: código y comentarios en inglés; español solo en strings visibles al usuario (`apps/mobile/lib/l10n/`, textos Svelte).
- Filosofías: invoca `flutter` antes de tocar `apps/mobile`, `sveltekit` antes de `apps/web|www`. `coder` implementa, `reviewer` verifica EN-code/ES-UI, `tester` corre builds.
- Evidencia antes que síntesis: cada afirmación sobre móvil cita `adb`/dumps; sobre web cita build/check.
- v0.x: sin compras reales, sin `Recalcular plan` en físico. Lo destructivo va al emulador `pallets_api36`.
- e2e Maestro físico-primero: siempre con flag (`mise run e2e:mobile`; setup único con `mise run e2e:mobile:first`, 2 taps con Remember). Nunca `maestro test` plano en físico: desinstala el driver y resetea el loop. Tras upgrade del CLI, repetir setup. Emulador `pallets_api36` como fallback.
- Una rama por change `openspec/changes/<nombre>`.

## Comandos

- `mise run dev:mobile|dev:web|dev:www` — dev por app
- `mise run e2e:mobile` — smoke pack Maestro en físico, cero taps (setup único: `mise run e2e:mobile:first`)
- `mise run build:all` / `mise run lint:all` — verificación monorepo
- `openspec list --json` — changes activos
