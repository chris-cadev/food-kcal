# Cómo exponer un atajo deep-link

```bash
# Android: shortcuts.xml apunta a la ruta; Flutter la abre con go_router
adb shell cmd shortcut get-default-launcher  # verificar launcher
```

Rutas: `app://log/scan`, `app://log/text`, `app://fridge/photo`.
