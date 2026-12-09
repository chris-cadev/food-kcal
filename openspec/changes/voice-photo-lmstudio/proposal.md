# Proposal

## Why

El micrófono y la foto hoy son mocks (el MIC solo rellena texto y la foto guarda un timestamp) y no hay backend real detrás: el enriquecimiento depende de `--dart-define=API_BASE_URL` sin `.env` ni LM Studio. Las gráficas de Stats quedaron parciales y el neón no audita contra el `index.html` original.

## What Changes

- Mic real con permiso `RECORD_AUDIO`: grabar, transcribir y llenar el quick-text; fallback `MIC_NO_DISPONIBLE_` sin red ni permiso.
- Foto real con `image_picker` (galería primero, cámara después): guarda pending con photoPath real y createdAt ISO, visible sin red.
- Backend detrás de `.env` (`apps/mobile/.env`, ignorado en git): `LM_STUDIO_URL`, `LM_STUDIO_KEY`, `LM_STUDIO_MODEL`; `EnrichService` con modos mock → http → LM Studio multimodal.
- Referencia congelada `docs/design-reference/index.html` copiada del original para auditoría visual.
- Gráficas Stats faltantes: macros apiladas x7, cal-bars 7 con long-press tooltip, panel ayuno/agua vacías; auditoría neón (`dim #A9B6C2`, amber, radio 0, glow solo primaria).

## Capabilities

### New Capabilities

- `voice-capture`: dictado por micrófono que transcribe y alimenta el log de texto.
- `photo-capture`: captura real de plato que guarda pending con foto visible offline.
- `lm-enrich`: enriquecimiento detrás de `.env` con LM Studio local multimodal.
- `stats-charts`: gráficas apiladas, barras calóricas y paneles vacíos con tooltips.

### Modified Capabilities

- `log-capture`: el MIC y la foto dejan de ser mocks y usan los nuevos servicios reales.

## Impact

- Afecta `apps/mobile` (permisos Android mic/cámara, nuevas dependencias `record`, `speech_to_text`, `image_picker`, `flutter_dotenv`), `docs/design-reference/`, e2e Maestro (nuevos asserts de sheets reales).
- Sin cambios en Drift salvo photoPath real; todo offline-first con fallback mock.
