# Setup (tutorial)

1. Instala `mise` (ya lo tienes en Omarchy) y Node 20+.
2. Clona `food-kcal`, entra a la carpeta.
3. `mise install` — fija pnpm 10 (`mise.toml` → `[tools] pnpm = "10"`). Verifica con `pnpm --version` (10.x).
4. `pnpm install` — instala web + www en un solo store. Genera `pnpm-lock.yaml`.
5. `mise tasks` — debes ver `dev:mobile`, `dev:web`, `dev:www`, `build:all`, `lint:all`.
6. `mise run lint:all` y `mise run build:all` — todo en verde vía Turborepo.
7. Por app: `mise run dev:mobile` (requiere Flutter SDK) | `mise run dev:web` | `mise run dev:www`.

Flujo principal: **pnpm** (no npm). Los wrappers cortos viven en mise; los pipelines con caché en turbo (`turbo.json`).
