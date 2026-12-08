# e2e-maestro Specification

## Purpose

Los e2e seleccionan por texto estable, afirman lo visible, son repetibles y reportan en CI.

## Requirements

### Requirement: Selectores por texto estable
El sistema SHALL exponer labels de semántica estables en widgets terminal para que Maestro use `tapOn: text` en vez de coordenadas; las coordenadas SHALL quedar solo como fallback documentado.

#### Scenario: Tap por texto en tabs
- **WHEN** el flow hace `tapOn: "[RETOS]"`
- **THEN** se abre Retos en cualquier tamaño de pantalla.

#### Scenario: Fallback documentado
- **WHEN** un control no puede tener label (shutter de cámara)
- **THEN** el flow usa `point:` con comentario que indica resolución y alternativa.

### Requirement: Asserts y sincronización
El sistema SHALL afirmar con `assertVisible` tras cada navegación y sincronizar con `extendedWaitUntil` en vez de screenshot inmediato.

#### Scenario: Screenshot sin negro
- **WHEN** se navega a Stats
- **THEN** el flow espera a `assertVisible: "> STATS_"` antes del screenshot y la captura nunca sale en negro por transición.

### Requirement: Hermeticidad y reporte
El sistema SHALL lanzar con `clearState: true`, etiquetar con `tags: [smoke]` y generar junit para CI.

#### Scenario: Corridas repetibles
- **WHEN** se corre `maestro test` dos veces seguidas
- **THEN** ambas pasan con la misma DB inicial vacía y el reporte junit existe.

### Requirement: Sin overflow en sheet
El sistema SHALL mostrar el add-sheet sin `BOTTOM OVERFLOWED` en pantallas 1280x2772.

#### Scenario: Sheet completo visible
- **WHEN** se abre `FK_ADD_SHEET`
- **THEN** no hay franja de overflow y Escanear es alcanzable con scroll.
