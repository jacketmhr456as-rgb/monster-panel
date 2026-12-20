# Presets

Recommended shapes for this deployment, so two installs never look identical and every
config answers like an ordinary web app:

| file | what it is |
|---|---|
| `inbound-vless-ws.json` | the inbound to create in the panel (VLESS over WebSocket, telemetry-style path, `?ed=2560`) |
| `client-link.example` | the client link shape (TLS to the public domain, `alpn=h2`, `fp=chrome`) |
| `shaping.json` | the traffic-shaping knobs the gateway already applies |

Number your configs `Monster1`, `Monster2`, ... — the apps still pick the fastest one
with their ping test.
