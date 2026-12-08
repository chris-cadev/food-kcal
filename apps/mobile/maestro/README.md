# Maestro e2e — food-kcal mobile

Flows por texto (Semantics), no por coordenadas. Ver
`openspec/changes/e2e-maestro-best-practices/` para el plan.

## Correr (físico)

```bash
# Setup único por dispositivo: instala el driver y lo deja persistente.
# Pide 2 prompts en HyperOS (uno por APK): marca Remember + Install en ambos.
mise run e2e:mobile:first

# Loop (cero taps): el flag salta install/uninstall si el driver ya está.
mise run e2e:mobile

# Solo smoke + reporte junit (CI)
maestro test --no-reinstall-driver --format JUNIT --output apps/mobile/maestro/junit.xml \
  --include-tags smoke apps/mobile/maestro/
```

Regla de oro: en físico, siempre con `--no-reinstall-driver` (o vía los
tasks). Un `maestro test` plano desinstala el driver al cerrar
(`AndroidDriver.close()`, verificado en PR mobile-dev-inc/Maestro#2682) y
el siguiente run vuelve a pedir taps.

## Driver y HyperOS

- El diálogo de "Instalar" es del driver (`dev.mobile.maestro` +
  `dev.mobile.maestro.test`), no del APK de la app. `Install vía USB`
  debe estar activado, pero HyperOS igual confirma cada paquete nuevo;
  el "Remember" muere con el uninstall, por eso todo run plano = prompts.
- Si el driver se corrompe o se actualiza el CLI de Maestro, repetir el
  setup: desinstalar el driver (`adb uninstall dev.mobile.maestro` y
  `dev.mobile.maestro.test`) + `mise run e2e:mobile:first`. No usar un run
  plano para reinstalar: desinstalaría al cerrar.
- Emulador `pallets_api36` (fallback): sin diálogo MIUI, no necesita setup;
  el flag es inocuo ahí.

## Reporte junit (CI)

Verificado contra `maestro test --help` (2.13.0): `--format JUNIT`,
`--output`, `--include-tags` / `--exclude-tags`,
`--[no-]reinstall-driver` existen.

```bash
maestro test --no-reinstall-driver --format JUNIT --output apps/mobile/maestro/junit.xml \
  --include-tags smoke apps/mobile/maestro/
```

## Convenciones

- `tapOn: "[TEXTO]"` — texto visible = label de Semantics, misma cadena.
- `extendedWaitUntil: visible:` antes de cada screenshot (nada de capturas a mitad de transición).
- `clearState: true` en cada `launchApp` (corridas repetibles).
- `point:` solo para el shutter de cámara (mock hoy) con resolución documentada.
- Tags: `smoke` en los 3 flows.

## Calibración histórica

- Pantalla ref 1280x2772 (Xiaomi 25080RABDG).
- Antes: taps a `y=2500` caían en la nav del sistema; `y=2300` tampoco era estable.
  Con texto ya no importa la densidad.
