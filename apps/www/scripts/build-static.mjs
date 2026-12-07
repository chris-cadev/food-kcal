import { mkdirSync, writeFileSync } from "node:fs";
mkdirSync(new URL("../build", import.meta.url), { recursive: true });
writeFileSync(
  new URL("../build/index.html", import.meta.url),
  "<!doctype html><title>Food Kcal v0.0</title><h1>Food Kcal v0.0</h1><p>Landing estática.</p>"
);
console.log("www-build-ok");
