# challenges Specification

## Purpose

Retos diarios y semanales con puntos internos, sin tienda ni compras, para sostener adherencia.

## Requirements

### Requirement: Grupos Diario y Semanal con tiempo restante
El sistema SHALL mostrar grupos `DIARIO n/m + 11h restantes` y `SEMANAL n/m + 6d restantes` con filas `icono cuadrado + título + subtítulo + barra + recompensa` (cubre S02, S45).

#### Scenario: Progreso diario
- **WHEN** el usuario registra 2 de 3 comidas del reto `Mantente constante`
- **THEN** la barra muestra `[████----] 2/3` y la fila sigue pendiente

### Requirement: Retos base sin canje
El sistema SHALL incluir `Balance calórico 90%`, `Mantente constante 3 registros`, `Come conscientemente 70pts x3`, `Empezar de nuevo 1ra comida` con recompensa solo en puntos internos.

#### Scenario: Reto completado
- **WHEN** se alcanza la meta del reto
- **THEN** la fila pasa a `COMPLETE_` y suma los puntos al total visible

### Requirement: Puntos como contador sin tienda
El sistema SHALL mostrar `PTS:3025` en cabecera sin botón de compra; no existe paywall USD ni monedas comprables (excluye S46 400/$24, 2200/$99, 4600/$225 y toda la Store S05/S23-S34).

#### Scenario: Toque en puntos
- **WHEN** el usuario toca el contador de puntos
- **THEN** se muestra desglose de puntos ganados, sin opción de compra

### Requirement: Sin tamagochi ni store
El sistema SHALL NOT incluir mascota Chita, corazones de mascota, fondos, hats, glasses, collars ni fur colors.

#### Scenario: Búsqueda de tienda
- **WHEN** el usuario busca `tienda` o `store` en la app
- **THEN** no existe ninguna ruta ni botón hacia tienda
