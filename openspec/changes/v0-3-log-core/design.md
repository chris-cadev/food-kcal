# Design

## Context

Ver `proposal.md` — Why. Estado: `apps/mobile/lib/main.dart` placeholder, `apps/web/src/routes/+page.svelte` placeholder, contratos en `docs/reference/contracts.md`. Referencia BitePal en `lab/bitepal-screen-tree/screen-tree.md` (S00 Home, S06 Add sheet). Sin backend en v0.2.

## Goals / Non-Goals

**Goals:**

- Captura offline-first con cola local y enriquecimiento simulado.
- Deep-links y bottom sheet paridad mínima con S06.
- Visor web lectura rápida (KBs, sin Wasm).

**Non-Goals:**

- Backend real, auth, fridge sharing, goals/stats, Store/Challenges (van a `v0-3-backend-compose` y siguientes).

## Decisions

- **Drift (SQLite) + cola local en móvil** (over Hive/SharedPrefs): tipado `PendingLog`, migración futura a sync; alternativa descartada por falta de queries.
- **go_router + shortcuts.xml para deep-links** (over rutas manuales): estándar documentado en `docs/how-to/deep-links.md`.
- **Enriquecimiento fake local** (over LLM nube): permite validar UI/cola sin red ni costos; se reemplaza en v0-3 sin cambiar specs.
- **Web solo lectura con datos mock locales** (over fetch API): visor funciona sin backend en v0.2.

## Risks / Trade-offs

- [Cámara sin Flutter SDK fijado] → Mitigación: documentar versión + `flutter doctor` en tasks.
- [Divergencia tipos mobile/web] → Mitigación: `docs/reference/contracts.md` como fuente única; `packages/` compartido en v0-3.
- [Fotos ocupan disco] → Mitigación: guardar path + miniatura, limpieza manual.

## Migration Plan

N/A (features nuevas). Rollback: revertir rama del change.

## Open Questions

Ninguna que cambie specs o tasks. Backend y auth se deciden en `v0-3-backend-compose`.
