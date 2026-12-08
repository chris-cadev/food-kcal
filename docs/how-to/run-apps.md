# Cómo correr cada app

```bash
mise run dev:mobile   # flutter run (requiere SDK + dispositivo/adb)
mise run dev:web      # cd apps/web && npm install && npm run dev
mise run dev:www      # cd apps/www && npm install && npm run dev
```

## Dev-loop móvil ↔ api

```bash
mise run dev:api          # servicio api en :8080 (SQLite local)
mise run dev:mobile:emu   # app en emulador contra http://10.0.2.2:8080
mise run dev:mobile       # app en físico por WiFi (LAN resuelta al invocar)
mise run dev:all          # api + móvil en paralelo (Ctrl+C los baja)
```

Sin `--dart-define=API_BASE_URL` la app corre en modo local: no intenta red.
Con api configurada, al abrir intenta un sync silencioso; si falla, la UI
no muestra error y la cola reintenta con backoff.

Alternativa por USB: `adb reverse tcp:8080 tcp:8080` y
`flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8080`.
