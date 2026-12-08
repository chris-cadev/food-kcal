<script lang="ts">
  import { listToday } from './today.remote';

  let { data } = $props();
  // Server-first paint from load(); the browser then refreshes from the
  // api service when it knows its device id, falling back to mocks offline.
  let fresh = $state<typeof data.entries | null>(null);
  let entries = $derived(fresh ?? data.entries);
  if (typeof window !== 'undefined') {
    let deviceId = window.localStorage.getItem('device_id');
    if (!deviceId) {
      deviceId = window.crypto.randomUUID();
      window.localStorage.setItem('device_id', deviceId);
    }
    listToday({ deviceId })
      .then((r) => {
        fresh = r;
      })
      .catch(() => {});
  }
  let hp = $derived(Math.min(6, entries.length + 1));
</script>

<svelte:head>
  <link rel="stylesheet" href="/app.css" />
</svelte:head>

<div class="t-panel mono">> FOOD-KCAL v0.1 [HOY] — RACHA:67</div>
<div class="t-panel">
  <span class="mono">HP </span>
  {#each Array(6) as _, i}
    <span class="hp-block {i < hp ? 'on' : ''}"></span>
  {/each}
  <span class="mono">HP {hp}/6</span>
</div>
<div class="t-panel mono">[!] RESUMEN_SEMANAL LISTO nov 30-dic 6 ---&gt;</div>
<div class="t-panel t-glow">
  <div class="mono">CAL_RESTANTES</div>
  <div class="mono" style="font-size:40px">1594</div>
  <div class="t-bar">[██------] 19/156g CARB</div>
  <div class="t-bar">[█-------] 6/65g GRASA</div>
  <div class="t-bar">[--------] 1/130g PROT</div>
</div>

<h1>Hoy</h1>
<p>Visor del día — lectura rápida.</p>

{#if entries.length === 0}
  <p>Sin registros hoy.</p>
{:else}
  <ul>
    {#each entries as entry (entry.id)}
      <li>
        {entry.name} — {entry.status === 'enriched' ? `${entry.kcal} kcal` : 'pendiente'}
        {#if entry.macros}
          <span>(C {entry.macros.c} / F {entry.macros.f} / P {entry.macros.p})</span>
        {/if}
        <a href={`/entry/${entry.id}`}>Ver</a>
      </li>
    {/each}
  </ul>
  <a href="/history">Ver todo</a>
{/if}
<div class="t-cmd">
  <button class="active">[HOY]</button>
  <button>[RETOS]</button>
  <button>[STATS]</button>
</div>
