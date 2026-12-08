# reactive-progress Specification

## Purpose

Retos, stats y goals reaccionan a datos reales y persisten localmente.

## Requirements

### Requirement: Retos derivados y accionables
El sistema SHALL derivar Diario/Semanal de 7 días, abrir desglose al tocar `PTS` sin paywall y permitir tocar cada fila para su detalle.

#### Scenario: Completar reto
- **WHEN** se alcanza la meta
- **THEN** la fila pasa a `COMPLETE_` y suma puntos.

### Requirement: Stats con filtro real
El sistema SHALL filtrar por `createdAt` según `weekOffset` (Lun-Dom), agrupar L-D por `weekday` y derivar score/macros; en vacío no muestra fijos 69/87/-19.

#### Scenario: Semana previa
- **WHEN** el usuario toca `[<]`
- **THEN** solo se ven logs de esa semana.

#### Scenario: Semana vacía
- **WHEN** no hay logs
- **THEN** TOTAL es 0 y el gráfico queda vacío.

### Requirement: Goals persistentes
El sistema SHALL persistir Cal/Macros/Pasos, Switch + Ligero/Clásico, SeekBar + Guardar y picker peso + Guardar; `Recalcular` SHALL seguir bloqueado en físico.

#### Scenario: Valor inválido
- **WHEN** se guarda `0` en calorías
- **THEN** se muestra `VALOR_FUERA_DE_RANGO_` y no se persiste.
