# Food Kcal — monorepo v0.0

App minimalista personal: log de comida + inventario de refri, offline-first con cola hacia LLM. Investigación previa en `lab/bitepal-screen-tree`.

## Estructura

- `apps/mobile` — Flutter (captura offline + atajos deep-link). Rutas futuras: `app://log/scan`, `app://log/text`, `app://fridge/photo`.
- `apps/web` — SvelteKit (visor syncado para conocidos).
- `apps/www` — Svelte estático (landing pública).
- `docs/` — Diátaxis: `tutorials/`, `how-to/`, `reference/`, `explanation/`.

## Cómo correr (mise)

```bash
mise run dev:mobile   # Flutter
mise run dev:web      # SvelteKit visor
mise run dev:www      # landing
mise run build:all    # verifica las 3 apps
mise run lint:all     # verifica estructura
```
