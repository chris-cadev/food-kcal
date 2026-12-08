# goals-settings Specification

## Purpose

Metas locales editables de calorías, macros, ayuno, agua, peso y pasos sin recalcular planes en dispositivo físico.

## Requirements

### Requirement: Edición de calorías macros pasos
El sistema SHALL permitir editar con EditText + `Guardar/Actualizar` las metas de calorías (ej 1.738), macros y pasos (ej 10.000) con validación de rango (cubre S35-S37, S41).

#### Scenario: Valor inválido
- **WHEN** el usuario guarda `0` o texto en calorías
- **THEN** se muestra error `VALOR_FUERA_DE_RANGO_` y no se persiste

### Requirement: Ayuno con switch y modo
El sistema SHALL ofrecer Switch de ayuno + modos `Ligero/Clásico` que habilitan la fila de Ayuno del HUD (cubre S38).

#### Scenario: Ayuno desactivado
- **WHEN** el Switch queda off
- **THEN** la fila Ayuno del HUD muestra `OFF_` y oculta `INICIO`

### Requirement: Agua con SeekBar y peso con picker
El sistema SHALL ofrecer SeekBar 0-100% para agua (ej 67%) y picker de peso en kg con `Guardar` (cubre S39-S40).

#### Scenario: Agua al 100%
- **WHEN** la SeekBar llega a 100%
- **THEN** el HUD marca el bloque de agua del HP como cumplido

### Requirement: Solo lectura de quemadas y modo inteligente
El sistema SHALL mostrar `Quemadas 209` y `Modo inteligente` como informativos; `Recalcular plan` SHALL estar deshabilitado en v0.x físico por ser destructivo (cubre S35 goals, respeta AGENTS.md).

#### Scenario: Intento de recalcular
- **WHEN** el usuario toca `Recalcular plan`
- **THEN** se muestra `NO_DISPONIBLE_EN_v0.x_` sin alterar metas
