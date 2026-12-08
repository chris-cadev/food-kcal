# Maestro e2e — food-kcal mobile

Flows por texto (Semantics), no por coordenadas. Ver
`openspec/changes/e2e-maestro-best-practices/` para el plan.

## Correr

```bash
# Primera vez en un dispositivo (instala driver, un tap manual)
mise run e2e:mobile:first

# Loop diario (reutiliza driver, cero taps)
mise run e2e:mobile

# Solo smoke + reporte junit (CI)
maestro test --no-reinstall-driver --format JUNIT --output apps/mobile/maestro/junit.xml \
  --include-tags smoke apps/mobile/maestro/
```

Si el driver se corrompe o se actualiza Maestro, corre una vez sin el
flag para reinstalarlo (`mise run e2e:mobile:first`). En HyperOS/MIUI el
diálogo de "Instalar" es del driver, no del APK; como opcional se puede
activar `Instalar vía USB` en Opciones de desarrollador.

## Reporte junit (CI)

Verificado contra `maestro test --help` (2.13.0): `--format JUNIT`,
`--output`, `--include-tags` / `--exclude-tags`,
`--[no-]reinstall-driver` existen.

```bash
maestro test --format JUNIT --output apps/mobile/maestro/junit.xml \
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
