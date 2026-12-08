# Design

## Context

Ver `proposal.md` — Why. Estado: `apps/mobile/lib/main.dart` placeholder, `apps/web/src/routes/+page.svelte` placeholder, agents genéricos sin filosofía, sin regla de idioma.

## Goals / Non-Goals

**Goals:**

- Estructura legible con alta localidad y tooling 2026 real.
- Filosofías documentadas como agents invocables y conectados en `AGENTS.md`.

**Non-Goals:**

- Features de producto (van en `v0-3-log-core`). Sin Drift/WorkManager funcionales más allá del andamio.

## Decisions

- **Mobile feature-first con `core/` + `features/` + `l10n/`** (over capas globales): localidad y lectura; alternativa package-por-tipo descartada por imports cruzados.
- **Riverpod 3 + generator + go_router + Drift andamio** (over setState/Bloc/manual): filosofía declarativa y DI reactiva estándar 2026.
- **Web por rutas con `load` + `*.remote.ts` + `hooks.server.ts`** (over SPA con fetch): server-first y progressive enhancement; `adapter-node` en web y `adapter-static` en www.
- **Agents `flutter.md` y `sveltekit.md`** (over un solo doc): cada filosofía con sus patrones y anti-patrones; `AGENTS.md` como índice de cuándo invocarlos.
- **EN-code/ES-UI con `l10n/` y revisión en reviewer** (over mezcla libre): código inglés testeable por lints, español solo en capa de presentación.

## Risks / Trade-offs

- [Mover placeholders rompe scripts] → Mitigación: actualizar `package.json`, `mise.toml` y `turbo.json` en el mismo change.
- [Flutter SDK sin fijar] → Mitigación: documentar versión 3.47.x en `docs/tutorials/setup.md` o `.fvmrc`.
- [CVE remote functions] → Mitigación: fijar Kit 2.70.4+/3.1.1+ y validación con schema en tasks.

## Migration Plan

Reestructurar en rama del change, verificar `mise run lint:all` y `build:all` en verde. Rollback: revertir rama (placeholders intactos en `v0-1` taggeado).

## Open Questions

Ninguna que cambie specs o tasks. Versión exacta de Dart/Flutter se fija en apply según `flutter --version` disponible.
