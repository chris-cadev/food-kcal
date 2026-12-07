# Cómo exponer vía Cloudflare Tunnel

```bash
cloudflared tunnel create food-kcal
cloudflared tunnel route dns food-kcal app.tudominio.com
cloudflared tunnel run food-kcal
```

Un hostname por servicio: `auth.*`, `api.*`, `app.*`. DNS: CNAME a `<uuid>.cfargotunnel.com`.
