# Food Kcal — monorepo v0.1

App minimalista personal: log de comida + inventario de refri, offline-first con cola hacia LLM. Investigación previa en `lab/bitepal-screen-tree`.

## Estructura

- `apps/mobile` — Flutter (captura offline + atajos deep-link). Rutas futuras: `app://log/scan`, `app://log/text`, `app://fridge/photo`.
- `apps/web` — SvelteKit (visor syncado para conocidos).
- `apps/www` — Svelte estático (landing pública).
- `docs/` — Diátaxis: `tutorials/`, `how-to/`, `reference/`, `explanation/`.

## Toolchain (v0.1)

**pnpm 10** workspaces + **Turborepo** (caché local) + **mise** (toolchains y wrappers).

```bash
mise install          # fija pnpm 10
pnpm install          # instala web + www
mise run dev:web      # visor en dev (turbo)
mise run dev:www      # landing en dev (turbo)
mise run dev:mobile   # Flutter (requiere SDK)
mise run build:all    # turbo run build + chequeo móvil
mise run lint:all     # turbo run lint check
```

Verificación: `mise run lint:all` y `mise run build:all` en verde.
