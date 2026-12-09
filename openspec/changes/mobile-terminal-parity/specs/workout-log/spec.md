# Spec Delta

## Purpose

Permite registrar entrenamientos desde el móvil y ver su efecto en las calorías restantes del día.

## ADDED Requirements

### Requirement: Búsqueda de entrenamiento con recientes y vacío con IA

El sistema SHALL ofrecer búsqueda de entrenamientos con recientes, resultados por tasa kcal/min y estado vacío con CTA de IA.

#### Scenario: Buscar fútbol

- **WHEN** el usuario escribe "Fútbol" en el buscador de entreno
- **THEN** el sistema muestra "Fútbol / Fútbol 30 min · 295 kcal".

#### Scenario: Vacío con CTA IA

- **WHEN** la búsqueda es "Caminata larga" sin resultados
- **THEN** el sistema muestra vacío y CTA "ANALIZAR ENTRENAMIENTO CON IA".

### Requirement: Detalle con chips de minutos y hora

El sistema SHALL mostrar detalle con chips 15/30/60/custom validado > 0, hora con selector día/hora/min y registro que suma quemadas.

#### Scenario: Registrar 30 min fútbol

- **WHEN** el usuario confirma 30 min a 9.83 kcal/min
- **THEN** el sistema suma 295 kcal y 30 m a Quemadas y vuelve a Hoy.

#### Scenario: Custom inválido

- **WHEN** el usuario ingresa 0 o vacío en minutos custom
- **THEN** el sistema muestra "USA UN NÚMERO > 0" y deshabilita registrar.
