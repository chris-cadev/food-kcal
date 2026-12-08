# Design

## Context

Estado actual: `AppTheme.light()` solo semilla verde M3, `HomeScreen` con `AppBar + ListView + FAB`, web `+page.svelte` solo lista. Ver proposal.md — Why. Hay que montar 6 capabilities sin mascota/store y reutilizar `log_queue` existente.

## Goals / Non-Goals

**Goals:**
- Un solo sistema de tokens que alimente Flutter y SvelteKit con los mismos valores.
- Reutilizar layout BitePal (S00-S46) traducido a paneles cuadrados y barras de bloques.
- HP/puntos como derivados locales sin backend.

**Non-Goals:**
- Mascota, store, compras USD, recálculo de plan en físico, cámara/mic reales (mock v0.x).

## Decisions

- **Tokens primero en Dart + CSS vars espejo:** `TerminalTokens` (bg `#0A0E14`, panel `#0E141B`, borde `#1E2A32`, texto `#E6EDF3`, cyan `#00F0FF`, magenta `#FF003C`, lima `#33FF66`, ámbar `#FFB000`, mono JetBrains Mono/IBM Plex Mono) + `app.css` con mismas vars. Alternativa: solo Flutter — se descarta porque web quedaría desfasada.
- **Componentes cuadrados base:** `TermPanel`, `TermBar([████--])`, `HpBlocks(6)`, `TermCommandBar` en Flutter; equivalentes Svelte en web. Alternativa M3 Expressive — se descarta porque impone radios 16-28 incompatibles con cyberpunk.
- **Home opción B sin hero:** statusline 56px + banner + cal/macros + logs + agua/peso/ayuno + command bar. Alternativa A con hero vacío — se descarta porque desperdicia 40% del fold sin mascota.
- **HP = 4 comidas + agua + rango kcal:** cálculo puro en provider/derived store, testeable sin UI. Alternativa HP = solo kcal — se descarta porque no premia hidratación ni constancia (retos S02 lo exigen).
- **Retos/puntos locales:** tabla o prefs `points_total`, sin BiteCoins ni paywall. Alternativa RevenueCat — fuera por AGENTS.md v0.x sin compras.
- **Goals con guard:** `Recalcular` deshabilitado con mensaje, resto editable con validación 500-10000 kcal / 0-100% agua. Alternativa permitirlo en emulador — se deja para change futuro `pallets_api36`.

## Risks / Trade-offs

- [Risk] Frialdad sin mascota → Mitigación: microcopy terminal en español (`boot ok_`, `log saved_`, `COMPLETE_`) y HP siempre visible.
- [Risk] Divergencia Flutter/web → Mitigación: tabla única de tokens en design + check `mise run lint:all` + screenshots comparados.
- [Risk] SeekBar/picker cuadrados rompen affordance M3 → Mitigación: mantener drag-handle y área touch 48dp aunque el thumb sea cuadrado.
- [Risk] Mic/cámara en HyperOS bloquean Maestro → Mitigación: flows con `text_log` y mocks; no exigir permisos en tests.

## Migration Plan

1. Merge solo planning; implementación en change aparte por tasks.md.
2. Rollback: borrar tokens/componentes nuevos, `HomeScreen` actual sigue intacto hasta el apply.
3. Verificación: `mise run build:all`, `flutter analyze`, `svelte-check`, screenshots ADB S00/S02/S03/S06 vs nuevos.

## Open Questions

- Ninguna que bloquee specs o tasks; paleta exacta cyan-lima vs verde-ámbar se fija en apply con muestra en dispositivo.
