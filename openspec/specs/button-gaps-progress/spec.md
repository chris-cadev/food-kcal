# button-gaps-progress Specification

## Purpose

Retos, stats y goals reaccionan a datos reales y persisten localmente sin backend.

## Requirements

### Requirement: Retos con progreso real y filas accionables
El sistema SHALL derivar Diario/Semanal de los logs, abrir desglose al tocar `PTS` sin paywall USD (S02/S45/S46 excluido) y permitir tocar cada fila para ver su detalle; el bloque Semanal SHALL derivarse de 7 días, no quedar fijo en 0/7.

#### Scenario: Completar reto
- **WHEN** se alcanza la meta de un reto
- **THEN** la fila pasa a `COMPLETE_` y suma puntos al total visible.

### Requirement: Stats navegables con filtro real
El sistema SHALL navegar semanas con `[<]/[>]` y `weekly_recap` filtrando los logs por `createdAt` de esa semana, con TOTAL/2x2, gráfico L-D por día real y score derivado; sin semana no hay datos inventados (S03/S42-44).

#### Scenario: Semana previa
- **WHEN** el usuario toca `[<]`
- **THEN** se cargan solo los logs de la semana previa manteniendo el layout.

#### Scenario: Semana vacía
- **WHEN** la semana no tiene logs
- **THEN** TOTAL es 0, el gráfico queda vacío y no se muestran 69/87/-19 fijos.

### Requirement: Goals persistentes
El sistema SHALL persistir Cal/Macros/Pasos con `Guardar/Actualizar`, Switch ayuno + Ligero/Clásico, SeekBar agua + Guardar y picker peso + Guardar (S35-S41); `Recalcular plan` SHALL seguir bloqueado en físico.

#### Scenario: Valor inválido
- **WHEN** se guarda `0` en calorías
- **THEN** se muestra `VALOR_FUERA_DE_RANGO_` y no se persiste.

#### Scenario: Agua al 100%
- **WHEN** la SeekBar llega a 100% y se guarda
- **THEN** el HUD marca el bloque de agua del HP como cumplido.
