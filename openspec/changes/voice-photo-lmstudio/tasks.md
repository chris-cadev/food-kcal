# Tasks

## 1. Base .env y referencia

- [x] 1.1 Copiar `index.html` original a `docs/design-reference/index.html` y verificar que existe como frozen
- [x] 1.2 Agregar `flutter_dotenv`, `image_picker`, `record`, `speech_to_text` a `pubspec.yaml` y verificar `flutter pub get` en verde
- [x] 1.3 Crear `apps/mobile/.env.example` con `LM_STUDIO_URL/KEY/MODEL` y gitignore de `.env`, y verificar que `.env` real no se commitea

## 2. Mic y foto reales

- [x] 2.1 Implementar dictado MIC (permiso, grabar, transcribir, llenar quick-text) con fallback `MIC_NO_DISPONIBLE_` y verificar en físico sin permiso y con permiso
- [x] 2.2 Implementar foto real (galería primero, cámara después) que guarda pending con photoPath real y verificar cola offline sin red
- [x] 2.3 Pedir permisos Android mic/cámara en manifest y verificar instalación debug sin errores

## 3. Backend LM Studio

- [x] 3.1 Crear `EnrichService` con modos mock → http → LM Studio multimodal y verificar mock por defecto sin `.env`
- [x] 3.2 Hibridar `ApiConfig` (dart-define override + dotenv fallback) y verificar e2e existente sigue verde sin `.env`
- [x] 3.3 Agregar unit test de fallback y modo LM con timeout 15s y verificar `flutter test` en verde

## 4. Gráficas y neón

- [x] 4.1 Implementar macros apiladas x7 y cal-bars 7 con long-press tooltip y verificar L–D en físico
- [x] 4.2 Implementar panel ayuno/agua vacías y auditar neón (dim `#A9B6C2`, amber, radio 0, glow solo primaria) contra referencia y verificar captura Maestro
- [x] 4.3 Correr `mise run lint:all`, `mise run build:all` y `mise run e2e:mobile` en físico y verificar todo verde
