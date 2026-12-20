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
