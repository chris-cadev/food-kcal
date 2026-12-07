# Por qué Flutter + Svelte

Flutter móvil: 4 targets oficiales, Impeller default desde 3.47 (ago 2026), probado por Bitepal (mismo caso: cámara + widgets + cola). Web Flutter descartada por payload Wasm 3-6MB antes del primer paint — para el visor en el súper con 4G no sirve.

SvelteKit web: misma cabeza declarativa (componentes = widgets, `$state` ≈ `setState`), compila a JS de KBs, abre instantáneo.

# Por qué monorepo + mise

1 dev, 3 apps, 1 runner (`mise tasks`). Sin turbo/nx: peso innecesario en v0.0.

# Decisiones del explore

Ver `lab/bitepal-screen-tree/screen-tree.md` (49 capturas, 48 dumps, 6 áreas) y `eval-plan.md`: atajo = launcher simple (no cámara en el atajo), offline-first con WorkManager/Room (Drift), LLM en nube con cola, invite-only para conocidos, Tunnel + DNS propio.
