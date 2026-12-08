# reactive-log Specification

## Purpose

Cada flecha de +LOG guarda algo real, con el tipo correcto y con feedback visible.

## Requirements

### Requirement: Cierre y limpieza con feedback
El sistema SHALL cerrar con `[X]`, vaciar con `[Borrar todo]` mostrando `Sin recientes_`, y dar feedback táctil en cada flecha.

#### Scenario: Cerrar sheet
- **WHEN** el usuario toca `[X]`
- **THEN** el sheet se cierra sin guardar.

#### Scenario: Borrar recientes
- **WHEN** el usuario toca `[Borrar todo]`
- **THEN** la lista queda vacía y muestra `Sin recientes_`.

### Requirement: Búsqueda y scan accionables
El sistema SHALL ofrecer mic con fallback, abrir el modal desde cada resultado S17 (morrón 9kcal, cebolla 4kcal, ensalada 354kcal), y en Scan S16 ofrecer `text_log` editable más `Mis comidas`.

#### Scenario: Sin permiso de mic
- **WHEN** el mic es denegado
- **THEN** la búsqueda por texto sigue funcionando y muestra `MIC_NO_DISPONIBLE_`.

#### Scenario: Guardar por texto en scan
- **WHEN** el usuario confirma `text_log`
- **THEN** se crea un log y el sheet se cierra con `log saved_`.

### Requirement: Guardado con kind y kcal reales
El sistema SHALL exponer `addFood` con kcal/macros escaladas por cantidad y guardar Peso/Agua/Entreno/Ayuno con `kind` `weight/water/workout/fasting` y cantidad pedida.

#### Scenario: Guardar huevo x1
- **WHEN** el usuario confirma `Huevo x1 piezas` (350kcal)
- **THEN** se crea un log con `kcal=350` y el HUD baja 350.

#### Scenario: Guardar agua
- **WHEN** el usuario guarda 250ml
- **THEN** se crea un log `kind=water` con 250ml y el HUD suma agua.
