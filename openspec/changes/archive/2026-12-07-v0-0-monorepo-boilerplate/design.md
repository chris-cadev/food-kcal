# Design

## Context

Ver `proposal.md` — Why. Repo nuevo `food-kcal`, sin código previo. Restricciones: mise 2026.12 disponible, Node 26, Flutter SDK en máquina (Android Studio + SDK), solo Linux/Omarchy (iOS se compila después en Mac). Todo el research previo está en `lab/bitepal-screen-tree` (screen-tree, eval-plan) como referencia, no como código a migrar.

## Goals / Non-Goals

Goals:
- Estructura monorepo navegable con un comando por app vía mise.
- Placeholders que compilen/linteen en vacío (flutter analyze, svelte-check) sin features.
- `docs/` Diátaxis inicial con lo ya decidido (offline-first, atajos deep-link, Flutter+Svelte, tunnel, invite-only pendiente).

Non-Goals:
- Ninguna feature (cámara, cola, LLM, auth, fridge, sync). Solo andamio.
- Sin backend en v0.0. Sin CI. Sin stores.

## Decisions

- **mise como runner** (over npm scripts/turbo): ya es el gestor en la máquina, un `mise.toml` por repo + tasks por app (`mise run dev:mobile`). Alternativa turbo: descartada por peso para 1 dev.
- **apps/mobile Flutter placeholder** (over RN/KMP): decisión del explore — 4 targets oficiales, Impeller default 3.47, probado por Bitepal. Placeholder con `pubspec.yaml`, `lib/main.dart` mínimo, `README` con rutas deep-link futuras.
- **apps/web SvelteKit + apps/www Svelte static** (over Flutter Web): web liviana (KBs) para visor en el súper con 4G; `adapter-auto` en web, `adapter-static` en www. Alternativa Flutter Web: descartada por payload Wasm 3-6MB.
- **docs/ Diátaxis** (over wiki suelta): `tutorials/` (setup), `how-to/` (tunnel, atajos), `reference/` (contratos cola/LLM, rutas), `explanation/` (por qué Flutter+Svelte, decisiones explore). Un archivo por framework/decisión.
- **AGENTS.md + opencode.json + .opencode/agents/** heredados del lab (plan/explore/coder/tester/reviewer): mismo deny-by-default.

## Risks / Trade-offs

- [Placeholder Flutter sin SDK fijado] → Mitigación: `.fvmrc` o doc de versión + `flutter doctor` en tasks.
- [SvelteKit web/www divergen] → Mitigación: `packages/` futuro para contrato compartido (tipos log/fridge); en v0.0 solo README que lo anuncia.
- [iOS no compila en Linux] → Mitigación: documentado como non-goal v0.0; CI Mac después.

## Migration Plan

N/A (repo nuevo). Rollback: borrar change / no mergear. Primer commit `v0.0` taggeable.

## Open Questions

Ninguna que cambie specs/enfoque/tasks. Backend (PocketBase vs Supabase RLS) y container auth quedan como docs `explanation/`, no código.
