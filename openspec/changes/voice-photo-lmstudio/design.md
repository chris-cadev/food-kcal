# Design

## Context

Ver propuesta: mic y foto son mocks, enriquecimiento solo por `--dart-define`, Stats parcial y neón sin auditar. Restricciones: offline-first, v0.x sin compras, e2e Maestro físico-primero, código EN y UI ES, radio 0.

## Goals / Non-Goals

**Goals:**

- Mic y foto reales con fallbacks visibles y cola intacta.
- `.env` local con LM Studio multimodal detrás de `EnrichService`.
- Referencia `docs/design-reference/index.html` frozen para auditoría.
- Stats con apiladas x7, cal-bars y vacíos + neón auditado.

**Non-Goals:**

- Detalle comida S94–S102 (change `food-detail-ia`).
- STT propio o modelo local en el móvil.

## Decisions

- **Audio con `record` + `speech_to_text`:** `record` graba y `speech_to_text` transcribe; alternativa descartada: solo una de ellas — grabar sin transcribir deja audio inútil para el log.
- **Foto con `image_picker` galería primero:** menor fricción de permisos; cámara después con `CAMERA` en manifest.
- **Híbrido `.env` + dart-define:** `flutter_dotenv` lee `apps/mobile/.env` (gitignore) con `LM_STUDIO_URL/KEY/MODEL`; `ApiConfig` mantiene dart-define como override para CI/e2e sin `.env`.
- **`EnrichService` con modos mock → http → LM:** mock por defecto preserva e2e verde; http usa batch/enrich actual; LM llama `POST /v1/chat/completions` multimodal.
- **Gráficas con CustomPainter existente:** extiende `_PuntPainter` con apiladas y cal-bars; alternativa descartada: `fl_chart` — peso y estilo no terminal.
- **Referencia copiada a `docs/`:** el HTML original se congela para comparar dim/amber/glow; no entra al bundle.

## Risks / Trade-offs

- [Risk] Permisos mic/cámara denegados en HyperOS → Mitigación: fallback `MIC_NO_DISPONIBLE_` y mock foto, e2e no exige permiso.
- [Risk] `.env` con URL LAN cambia por WiFi → Mitigación: `.env.example` documenta IP, dart-define override en mise.
- [Risk] LM Studio lento en físico → Mitigación: timeout 15s + mock, analyzing cancelable.

## Migration Plan

- Aditivo: nuevas deps y permisos; sin `.env` todo funciona como hoy. Rollback = revert del change y `flutter pub get`.

## Open Questions

- Ninguna que cambie specs o tareas; la URL exacta de LM Studio se define en `.env` local.
