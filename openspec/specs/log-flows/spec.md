# log-flows Specification

## Purpose

Flujos de registro rápido desde el sheet terminal: escanear, buscar, describir, ingreso directo, agua, peso y entreno con modales consistentes.

## Requirements

### Requirement: Add-sheet terminal con 4 filas + 4 acciones
El sistema SHALL mostrar sheet `> NUEVO_LOG_` con filas Entrenamiento/Peso/Agua/Ayuno (cada una con valor y botón `>` o `INICIO`) y footer con `INGRESAR / DESCRIBIR / BUSCAR / ESCANEAR_ALIMENTO` (cubre S06, S15, S22 workout 201kcal, S20 0ml, S21 79,5kg, Ayuno 17:45).

#### Scenario: Inicio de ayuno
- **WHEN** el usuario toca `INICIO` en la fila Ayuno programado
- **THEN** el ayuno pasa a activo y la fila muestra temporizador

### Requirement: Escanear alimento con cámara
El sistema SHALL ofrecer cámara con preview, close, flash, gallery, shutter, entrada `text_log` y acceso a `Mis comidas` (cubre S16; en v0.x se permite mock sin disparar real).

#### Scenario: Entrada por texto desde cámara
- **WHEN** el usuario escribe en `text_log` dentro de Scan
- **THEN** el texto se encola como log pendiente sin salir del sheet

### Requirement: Buscar con mic y tabs
El sistema SHALL ofrecer búsqueda con EditText + mic (RECORD_AUDIO), tabs Recientes/Guardadas, `Borrar todo` y lista con botón agregar (cubre S17: morrón 9kcal, cebolla 4kcal, ensalada huevo 354kcal).

#### Scenario: Borrado de recientes
- **WHEN** el usuario toca `Borrar todo` en Recientes
- **THEN** la lista queda vacía y muestra estado `Sin recientes_`

### Requirement: Modal de ingrediente y quick-add
El sistema SHALL mostrar modal con bookmark, `kcal/C/F/P`, selector Piezas/Gramos, `-/+`, EditText cantidad `1` y botón `Agregar` (cubre S18 describe, S19 quickadd e Ingresar kcal).

#### Scenario: Agregar con cantidad
- **WHEN** el usuario pone cantidad `2` en Piezas y toca `Agregar`
- **THEN** se crea un log con el doble de kcal/macros y el sheet se cierra con `log saved_`

### Requirement: Sheets de agua peso entreno
El sistema SHALL ofrecer sheets de agua (ml + presets), peso (picker kg) e inicio/entreno con `Guardar` que actualizan el HUD (cubre S20, S21, S22).

#### Scenario: Guardado de peso
- **WHEN** el usuario guarda `79,5 kg`
- **THEN** la fila Peso del HUD muestra el nuevo valor y el log queda en historial
