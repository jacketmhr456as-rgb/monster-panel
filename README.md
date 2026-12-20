<div align="center">

# ⚡ Monster

**A self-hosted web platform in one container: a static product site, a realtime gateway and a private admin console, behind automatic HTTPS.**

Monster is a compact, production-ready stack for small teams that want their website and realtime backend on one server. One container runs the site, the gateway and the console; one volume keeps the data. It deploys as-is on Railway or any Linux VPS with Docker.

</div>

---

## What is inside

**Website**
- A complete, fast static site served by nginx: landing page, pricing, docs, blog, changelog, status page, sign-in and sign-up pages
- SEO basics out of the box: `robots.txt`, `sitemap.xml`, canonical URLs, Open Graph tags, web manifest, favicon
- Security headers on every reply: HSTS, CSP, `X-Frame-Options`, `Referrer-Policy`, `Permissions-Policy`, `nosniff`
- gzip compression, ETags and long-lived caching for static assets
- Unknown paths and backend errors show the site's own pages, never a default server page

**Realtime API**
- WebSocket and HTTP/2 streaming endpoints on telemetry-style paths, each install gets its own random paths
- Realtime stream requests carry authenticated, encrypted payloads with random padding and connection reuse; an HTTPS edge in front only sees opaque bytes
- Tuned keepalives, connection pooling and resumable upload streams
- Endpoints answer only to real clients; everything else gets the site's normal 404 page

**Admin console**
- Served from a private, randomly generated path, gated by an HTTP-only cookie
- No default credentials printed anywhere; the first login is set with `MONSTER_ADMIN_USER` / `MONSTER_ADMIN_PASS`
- Login rate limiting at the proxy layer
- API documentation endpoints are disabled in production

**Operations**
- Health check at `/`, automatic restarts, daily backups of the data volume
- Quiet logs by default: the platform log shows a plain web server; the full log stays private in the volume
- Multi-arch images (amd64 and arm64), automatic TLS on a VPS, managed HTTPS edge on Railway

---

## Deploy on Railway

1. Create a new Railway project from this repository. Railway builds the `Dockerfile`.
2. Add a persistent volume mounted at `/etc/monster-panel`.
3. In **Settings → Networking**, generate a public domain for port **8080**.
4. Set the variables in the **Variables** tab:

```env
PORT=8080
MONSTER_ADMIN_USER=you
MONSTER_ADMIN_PASS=a-long-strong-password
```

5. Deploy. Open the deploy log and look for the `[web] listening` line and the panel address block, which prints the console address.

Run a single replica; the data store is SQLite on the volume. Keep the service on the standard HTTPS edge; you do not need a TCP proxy.

---

## Any Linux VPS

Open one TCP port in the provider's firewall (443 by default), then run:

```bash
docker run -d --name monster --restart unless-stopped \
  -p 443:8080 -v monster-data:/etc/monster-panel \
  -e MONSTER_ADMIN_USER=you -e MONSTER_ADMIN_PASS=a-long-strong-password \
  your-image
```

Without a domain, a free `IP.sslip.io` hostname is used.

---

## Management

```bash
docker logs -f monster        # follow logs
docker restart monster        # restart
```

---

## Configuration

All variables are optional. The common ones:

| Variable | Default | Description |
|---|---|---|
| `PORT` | `8080` | The public port |
| `PANEL_DOMAIN` | auto | Public hostname (Railway fills `RAILWAY_PUBLIC_DOMAIN`) |
| `MONSTER_ADMIN_USER` / `MONSTER_ADMIN_PASS` | `admin` / `admin` | Fixed login, enforced on every start |
| `PANEL_SECRET_PATH` | random `admin-<hex>` | The console path |
| `WS_SECRET_PATH` | random `api/v2/telemetry/socket-<hex>` | The realtime path |

The full list with comments lives in [`DEPLOYMENT.md`](DEPLOYMENT.md).

### Console access

The console address is random for every install and is never printed in the platform log. Visiting the console sets a short-lived cookie; without that cookie the console API and assets answer with the site's normal 404 page.

---

## Architecture

```
                  HTTPS edge (Railway) or :443 (VPS, TLS)
                                   │
                         gateway (nginx, one port)
      ┌───────────────┬────────────────────────┬─────────────────────┐
  static site     realtime API               console             ops / health
  /  /assets      /api/v2/telemetry/*        /monster-admin-*     /healthz
      │              │                        │                   /api/v1/*
  built site    app core (private, 127.0.0.1)  admin service      monitor loop
                :10001 WS  :10002 XHTTP  :10003 HTTPUpgrade  :2053
                └──────────────── private network ────────────────┘
                                   │
              /etc/monster-panel (volume: db, logs, backups, paths, brand)
```

Three transports, one edge: WebSocket, XHTTP and HTTPUpgrade all terminate on the same
public port and land on private localhost ports, so the outside world only ever sees a
single HTTPS website.

## Requirements

- Linux server with 1 vCPU and 1 GB RAM or more (or a Railway service)
- One open TCP port (VPS) or a managed HTTPS domain (Railway)
- Docker 24+ for VPS installs

## License

Built on open-source components; each keeps its own license.
