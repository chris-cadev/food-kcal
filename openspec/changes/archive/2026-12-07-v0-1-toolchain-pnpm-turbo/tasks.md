# Tasks

## 1. Workspaces pnpm

- [x] 1.1 Crear `pnpm-workspace.yaml` con `packages: ["apps/web", "apps/www"]`. Verificar con `pnpm list -r --depth -1` que lista web y www.
- [x] 1.2 Fijar pnpm vía mise (`mise use pnpm@10` o pin en `mise.toml`) y documentar versión. Verificar con `pnpm --version` = 10.x.
- [x] 1.3 Generar `pnpm-lock.yaml` con `pnpm install` en raíz y versionarlo. Verificar que existe y `git status` lo muestra como nuevo.

## 2. Turborepo

- [x] 2.1 Crear `turbo.json` con pipelines `build` (dependsOn `^build`, outputs `build/**`, `dist/**`), `lint`/`check` sin outputs, `dev` con `cache: false` y `persistent: true`. Verificar con `turbo run build --dry=json` que incluye web y www.
- [x] 2.2 Agregar `turbo` como devDependency del workspace raíz. Verificar con `pnpm list -r turbo`.
- [x] 2.3 Ignorar `.turbo/` y `pnpm` store en `.gitignore`; prohibir otros lockfiles (`package-lock.json`, `bun.lock*`, `yarn.lock`). Verificar con `git check-ignore .turbo` y ausencia de locks ajenos.

## 3. Adelgazar mise

- [x] 3.1 Reescribir `mise.toml`: `build:all` → `turbo run build`, `lint:all` → `turbo run lint check`, `dev:web/www` → `turbo run dev --filter=...`. Verificar con `mise run build:all` y `mise run lint:all` en verde.
- [x] 3.2 Actualizar `docs/tutorials/setup.md` (pnpm vía mise, `pnpm install`, flujos turbo). Verificar que menciona pnpm 10 y no npm como flujo principal.
- [x] 3.3 Actualizar `README.md` raíz (comandos nuevos). Verificar que los 3 comandos de verificación del README pasan.

## 4. Integración

- [x] 4.1 Borrado limpio + reinstall: `rm -rf node_modules apps/*/node_modules && pnpm install` y `mise run build:all` verde. Verificar salida sin errores.
- [x] 4.2 Commit del change + tag `v0.1`. Verificar con `git log --oneline` y `git tag`.
