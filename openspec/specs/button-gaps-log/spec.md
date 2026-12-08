# button-gaps-log Specification

## Purpose

El sheet de registro cierra sus botones muertos y guarda cantidades reales con el tipo correcto.

## Requirements

### Requirement: Cierre y limpieza reales
El sistema SHALL cerrar el sheet con `[X]` y vaciar recientes con `[Borrar todo]` (S06/S17).

#### Scenario: Cerrar sheet
- **WHEN** el usuario toca `[X]`
- **THEN** el sheet se cierra sin guardar.

#### Scenario: Borrar recientes
- **WHEN** el usuario toca `[Borrar todo]`
- **THEN** la lista de recientes queda vacía y muestra `Sin recientes_`.

### Requirement: Búsqueda con mic y resultados accionables
El sistema SHALL ofrecer mic con permiso `RECORD_AUDIO` y fallback a texto, y cada resultado (morrón 9kcal, cebolla 4kcal, ensalada 354kcal) SHALL abrir el modal (S17).

#### Scenario: Sin permiso de mic
- **WHEN** el mic es denegado
- **THEN** la búsqueda por texto sigue funcionando y muestra `MIC_NO_DISPONIBLE_`.

### Requirement: Scan con entradas reales
El sistema SHALL ofrecer en Scan `text_log` editable y acceso a `Mis comidas` (S16) sin exigir cámara real en v0.x.

#### Scenario: Guardar por texto en scan
- **WHEN** el usuario escribe en `text_log` y confirma
- **THEN** se crea un log con ese texto y el sheet se cierra con `log saved_`.

### Requirement: Modal persiste kcal reales
El sistema SHALL guardar desde el modal un log de comida con `kcal/macros` escalados por cantidad (S18/S19), no solo texto, para que el `rest` se mueva.

#### Scenario: Guardar huevo x1
- **WHEN** el usuario confirma `Huevo x1 piezas` (350kcal)
- **THEN** se crea un log con `kcal=350` y el HUD baja 350.

### Requirement: Cantidades y tipos correctos
El sistema SHALL pedir cantidad en Peso/Agua/Entreno/Ayuno y guardar con `kind` `weight/water/workout/fasting` en vez de `text` genérico.

#### Scenario: Guardar agua
- **WHEN** el usuario guarda 250ml
- **THEN** se crea un log `kind=water` con 250ml y el HUD suma agua.

### Requirement: Modal en español
El sistema SHALL mostrar `Piezas/Gramos`, `Agregar`, bookmark funcional y macros escaladas por cantidad (S18/S19) con UI en español.

#### Scenario: Cambiar cantidad
- **WHEN** el usuario sube a cantidad 2
- **THEN** las kcal/macros mostradas se duplican antes de guardar.
