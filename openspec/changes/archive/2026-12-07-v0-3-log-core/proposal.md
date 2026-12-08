# Proposal

## Why

BitePal demuestra el flujo (Add sheet + Home + cola) pero `apps/mobile` y `apps/web` siguen en placeholder v0.0 sin captura real. Necesitamos el núcleo de log offline-first antes de goals, stats o backend.

## What Changes

- `apps/mobile`: bottom sheet agregar (scan foto, buscar texto, describir, quick-add), lista Hoy, cola local `PendingLog` (pending → enriched), deep-links `app://log/scan`, `app://log/text`.
- `apps/web`: visor lectura de logs del día (pendiente/enriquecido con kcal y macros).
- Contratos `docs/reference/contracts.md` como fuente; sin Store/Challenges/paywall; sin `Recalcular plan`; sin backend real (enriquecimiento simulado local).
- **BREAKING**: ninguno (features nuevas sobre placeholders).

## Capabilities

### New Capabilities

- `log-capture`: captura offline de comidas (foto/texto), cola pending/enriched, modal ingrediente y deep-links.
- `home-today`: lista Hoy y Ver todo en móvil + visor día en web.

### Modified Capabilities

Ninguna.

## Impact

- Afecta `apps/mobile` (Flutter: go_router, cámara, Drift/cola), `apps/web` (SvelteKit visor), `docs/reference/contracts.md` (aclarar estados).
- Sin cambios en `apps/www`, toolchain ni tunnel. Backend/LLM real queda para `v0-3-backend-compose`.
