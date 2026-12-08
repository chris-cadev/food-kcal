# terminal-theme Specification

## Purpose

Define el lenguaje visual terminal cuadrado neón compartido por mobile y web, sin copiar colores pastel de BitePal.

## Requirements

### Requirement: Paneles cuadrados con borde neón
El sistema SHALL renderizar todos los paneles con `border-radius 0`, borde 1px `#1E2A32` sobre fondo `#0A0E14` y texto `#E6EDF3`.

#### Scenario: Home con paneles cuadrados
- **WHEN** el usuario abre Hoy en mobile o web
- **THEN** ningún panel muestra esquinas redondeadas y los bordes son visibles en modo oscuro

### Requirement: Tipografía monoespaciada para datos
El sistema SHALL usar fuente monoespaciada para números (kcal, macros, HP, puntos) y sans para etiquetas en español.

#### Scenario: Cifras mono
- **WHEN** se muestra `1.594` kcal o `HP 4/6`
- **THEN** la cifra usa variante tabular/mono y no cambia de ancho al actualizarse

### Requirement: Barras de bloques y HP sin emojis
El sistema SHALL representar progreso con bloques `[████--]` y HP con 6 cuadritos cuadrados rellenos, nunca con emojis.

#### Scenario: HP medio
- **WHEN** el HP es 4/6
- **THEN** se ven 4 cuadritos rellenos neón y 2 vacíos con outline, más texto `HP 4/6` legible por lector de pantalla

### Requirement: Estados glow solo en acción primaria
El sistema SHALL reservar glow neón para CTA primaria (`+LOG`, `Guardar`, `Agregar`) y usar borde plano en el resto.

#### Scenario: CTA destacada
- **WHEN** hay un panel con `Guardar` y un panel informativo
- **THEN** solo `Guardar` tiene glow, el informativo tiene borde plano
