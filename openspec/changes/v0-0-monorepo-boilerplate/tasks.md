# Tasks

## 1. Raíz monorepo

- [x] 1.1 Crear `mise.toml` con tasks `dev:mobile`, `dev:web`, `dev:www`, `build:all`, `lint:all`. Verificar con `mise tasks` que lista las 5.
- [x] 1.2 Crear `README.md` raíz (qué es food-kcal, estructura apps/docs, cómo correr con mise). Verificar que menciona las 3 apps y docs/.
- [x] 1.3 Crear `.gitignore` (Flutter build/, node_modules, .svelte-kit, .env). Verificar con `git status --short` limpio tras scaffolds.
- [x] 1.4 Crear `AGENTS.md`, `opencode.json`, `.opencode/agents/` (5 agentes heredados del lab). Verificar que existen los 5 .md.

## 2. Placeholders apps

- [x] 2.1 Scaffold `apps/mobile` Flutter mínimo (`pubspec.yaml`, `lib/main.dart` hola-mundo, README con rutas futuras `app://log/scan`). Verificar con `flutter analyze` sin errores (si SDK presente; si no, documentar versión en README).
- [x] 2.2 Scaffold `apps/web` SvelteKit mínimo (package.json, `src/routes/+page.svelte`, README). Verificar con `npm run check` o `svelte-check` en vacío.
- [x] 2.3 Scaffold `apps/www` Svelte static (`adapter-static`, landing "Food Kcal v0.0"). Verificar con `npm run build` genera `build/index.html`.

## 3. Docs Diátaxis

- [x] 3.1 Crear `docs/tutorials/setup.md` (mise, Flutter, Node). Verificar que un tercero puede seguirlo paso a paso.
- [x] 3.2 Crear `how-to/` (atajos deep-link, tunnel Cloudflare, correr cada app). Verificar que cada how-to tiene comandos copiables.
- [x] 3.3 Crear `reference/` (contrato log/fridge/cola-LLM, rutas deep-link). Verificar que define tipos sin ambigüedad.
- [x] 3.4 Crear `explanation/` (por qué Flutter+Svelte, por qué monorepo+mise, decisiones explore). Verificar que cita screen-tree del lab.

## 4. Integración

- [x] 4.1 Correr `mise run lint:all` y `mise run build:all` en verde. Verificar salida sin errores.
- [ ] 4.2 Commit inicial `v0.0` + tag. Verificar con `git log --oneline` y `git tag`.
