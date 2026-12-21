# Traffic shaping

How traffic leaves this deployment so it reads like an ordinary website.

## Layers

1. **Gateway (nginx, one port)**
   - HTTP/2 on the public listener, warm keep-alive connections (180 s, 100k requests)
   - `gzip` + long-lived cache on static assets, security headers on every reply
   - 404/500 render the site's own pages (`decoy/404.html`, `decoy/50x.html`), never a default server page
   - small public API surface (`/api/v1/status`, `/api/v1/version`) that a website of this kind would plausibly have

2. **Realtime paths**
   - telemetry-style paths (`/api/v2/telemetry/socket-<random>`) with `?ed=2560` early data
   - per-install random paths, kept in the volume, so two installs never look identical
   - website-like headers on the realtime answers (`Cache-Control: no-store`, `X-Content-Type-Options`, `Referrer-Policy`)

3. **Transport**
   - VLESS over WebSocket, TLS to the public domain (`alpn=h2`, `fp=chrome`)
   - numbered config names (`Monster1`, `Monster2`, ...) — the apps pick the fastest by ping test

4. **Quiet routing**
   - a one-time database seeder keeps torrent traffic and QUIC from leaving the server,
     so the outbound profile stays web-like (bittorrent protocol, ports 6881-6889 / 6969 /
     1214 / 4117 / 4242 / 4661-4666 / 13000-13020 / 51413, and quic)

## Presets

See `presets/` for the inbound shape, the client link and the shaping knobs.

## Hardening (against a platform that watches egress)

- **Egress cap**: the monitor loop sums today's proxied bytes from the nginx egress log.
  Past `EGRESS_DAILY_LIMIT` (50 GB) the realtime path goes 503; past `EGRESS_CRITICAL_LIMIT`
  (100 GB) the whole site goes 503 except `/healthz`. UTC-day rollover resets the window.
- **Abuse prevention**: `blocklist.txt` domains become xray routing rules (seeder), and the
  realtime path carries a per-connection `limit_rate` (`USER_RATE`, default 5m).
- **Masked admin**: the panel API answers the site's 404 without a session cookie; probes are
  logged to a private file, never to stdout.
- **Kill switch**: `POST /__monster_kill_<secret>` and `/__monster_revive_<secret>` flip a flag
  file; the monitor re-renders and reloads nginx. Checked on every restart too.
- **Quiet core**: the core runs masked as `httpd-worker` with its output in a private log.
- **Health**: `GET /healthz` is a no-I/O 200 (503 when stopped).
- **Monitoring**: every 300 s a snapshot (mode, bytes, active connections) goes to a private
  alert log and, if set, to `MONSTER_ALERT_WEBHOOK`.

## Traffic path (exact)

```
client ──HTTPS/2──▶ Railway edge ──plain HTTP──▶ nginx :$PORT
                                                  │
        ┌─────────────────────────────────────────┼──────────────────────────┐
        ▼                                         ▼                          ▼
   GET /  → static site                  GET/POST /api/v2/telemetry/*   GET /monster-admin-*
   (gzip, cache, HSTS/CSP)               → 127.0.0.1:10001 ws           → 127.0.0.1:2053
   404/500 → site's own pages            → 127.0.0.1:10002 xhttp         (cookie-gated API)
                                         → 127.0.0.1:10003 httpupgrade
        └──────────────── private 127.0.0.1 network ────────────────┘
```

- every realtime leg carries `limit_rate $USER_RATE` and writes one egress line
  (`$time_iso8601 $bytes_sent`) to the private egress log;
- the site leg answers with gzip + long-lived cache + security headers;
- the console leg answers the site's 404 without a session cookie;
- `/healthz` is a no-I/O 200 (503 when stopped), `stub_status` is internal-only.

All three realtime transports terminate on the single public port and land on private
localhost ports, so the edge only ever sees one HTTPS website.
