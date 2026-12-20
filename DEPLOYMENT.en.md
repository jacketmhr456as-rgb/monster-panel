# 🚀 Step-by-Step Railway Deployment Guide

This guide is designed for **beginners and everyday users** to deploy the **monster-panel proxy management dashboard** with a camouflaged decoy frontend on **Railway** from start to finish in just a few minutes.

[🇮🇷 نسخه فارسی (Persian Version)](DEPLOYMENT.md) | [🏠 Back to Main README](README.en.md)

---

## 🎯 Quick Roadmap (What we will do in 5 minutes)

1. **Step 1:** Fork the project repository on GitHub
2. **Step 2:** Create a new project on Railway and connect to GitHub
3. **Step 3:** Set secret paths (Environment Variables)
4. **Step 4:** Attach a persistent Volume to keep users and settings safe
5. **Step 5:** Generate a free public domain and verify the camouflage site
6. **Next Step:** Log into the panel and create your VPN configs

---

### 🔹 Step 1: Fork the Repository

1. Log in to your [GitHub.com](https://github.com) account.
2. Click the **Fork** button (top right) to create a copy under your account.
3. 💡 **Pro-Tip (Stealth & Anti-Detection):** Under **Repository name**, change the repository name to a random or generic name (e.g. `my-cloud-portfolio`, `docs-template`, `notes-app`, etc.) instead of keeping default keywords like `vpn`, `monster-panel`, or `panel` so automated scanners and monitors cannot identify it.
4. Click **Create fork**.

---

### 🔹 Step 2: Create Project on Railway

1. Go to [railway.app](https://railway.app) and sign in with GitHub.
2. Click **+ New Project**.
3. Select **Deploy from GitHub repo**.
4. Choose the repository you forked in Step 1.
5. Click **Deploy Now**.

---

### 🔹 Step 3: Configure Secret Variables (Variables Tab)

To protect your panel and disguise your connection paths, set up 3 environment variables:

1. In your Railway project, click on your service card.
2. Go to the **Variables** tab at the top.
3. Click **+ New Variable** and add these 3 variables:

| Variable Name | Recommended Value | Plain English Purpose |
| :--- | :--- | :--- |
| `PANEL_SECRET_PATH` | `admin-hub` | Obfuscated web path to access your monster-panel admin panel (e.g. `my-panel`) |
| `MODE` | `normal` | `normal` / `daily` / `critical` / `killed` operating mode |
| `USER_RATE` | `5m` | per-connection rate limit on the realtime path |
| `EGRESS_DAILY_LIMIT` | `50GB` | bytes before the realtime path goes 503 |
| `EGRESS_CRITICAL_LIMIT` | `100GB` | bytes before the whole site goes 503 |
| `MONSTER_KILL_SECRET` | empty | secret for the kill / revive endpoints |
| `MONSTER_ALERT_WEBHOOK` | empty | webhook for the 300 s monitoring snapshot |
| `WS_SECRET_PATH` | `api/v2/stream` | Secret WebSocket stream path for encrypted proxy traffic |
| `PANEL_DOMAIN` | auto | public domain of the service (Railway sets `RAILWAY_PUBLIC_DOMAIN` by itself) |
| `MONSTER_ADMIN_USER` | `admin` | your panel login (set this and the password so `admin/admin` is not the real login) |
| `MONSTER_ADMIN_PASS` | `admin` | your panel password (strong, 12+ chars) |
| `TZ` | `Asia/Tehran` | Timezone for accurate logs and traffic reset dates |

---

### 🔹 Step 4: Attach a Persistent Volume ⚠️ Crucial Step

> [!IMPORTANT]
> Railway cloud containers reset whenever redeployed. If you skip this step, all created users and settings will be wiped on restart!

1. In the same service view, go to the **Volumes** tab (or click `+ New` -> `Volume`).
2. Set the **Mount Path** precisely to:
   ```text
   /etc/monster-panel
   ```
3. Click **Add** or Save.

---

### 🔹 Step 5: Generate a Free Public Domain

1. Go to the **Settings** tab in your service.
2. Scroll down to **Networking** / **Public Networking**.
3. Click **Generate Domain**.
4. You will get a free SSL-enabled domain like:
   ```text
   personal-cloud-app-production-xxxx.up.railway.app
   ```
5. **Verification Test:** Open this domain in your browser:
   - You should see a sleek **Cloud Platform landing page (Camouflage Decoy)**. This hides the real purpose of your server from automated crawlers and active network probing.

---

## 🏗 How It Works (Visual Architecture)

```
                       ┌──────────────────────────────────────────────┐
                       │        User / Internet (Port 443 with TLS)   │
                       └──────────────────────┬───────────────────────┘
                                              │
                                              ▼
                              ┌───────────────────────────────┐
                              │  Central Nginx Proxy ($PORT)  │
                              └───────┬───────────────┬───────┘
                                      │               │
            ┌─────────────────────────┼───────────────┴─────────────────────────┐
            │ Public: /               │ Admin Panel: /admin-hub/                │ Tunnel: /api/v2/stream
            ▼                         ▼                                         ▼
 ┌──────────────────────┐  ┌──────────────────────┐                ┌───────────────────────┐
 │ Cloud Decoy Landing  │  │  monster-panel Admin Panel   │                │ Xray VLESS Core Engine│
 │ (High-tech Disguise) │  │  (Internal Port 2053)│                │ (Internal Port 10001) │
 └──────────────────────┘  └──────────────────────┘                └───────────────────────┘
```

---


### Persistence (recommended)

Mount a volume at `/etc/monster-panel` so the panel database, tokens and settings survive redeploys:

| Mount path | Purpose |
|---|---|
| `/etc/monster-panel` | panel database (SQLite), node-token key, admin seed file |

Without a volume, every redeploy starts from a fresh panel (new random secret, empty client list).


### What the gateway does behind the scenes

- **HTTP/2** on the public listener, warm keep-alive connections (180 s, 100k requests) so the
  traffic pattern looks like a normal website with persistent connections.
- **Own error pages**: unknown paths and backend errors render the site's 404 / 50x pages, never
  a default nginx page.
- **Small public API surface**: `/api/v1/status` and `/api/v1/version` return plain JSON, like any
  web app would.
- **Per-install identity**: if `PANEL_SECRET_PATH` / `WS_SECRET_PATH` are not set, each install
  generates its own random paths (kept in `/etc/monster-panel/paths.env`), so two deployments
  never look identical.
- **Quiet routing**: a one-time database seeder adds routing rules that keep torrent traffic and
  QUIC from leaving the server, so the outbound profile stays web-like. It only touches a valid
  config and never restarts the core because of itself.


### XHTTP transport

Create a second inbound with `network=xhttp` on port `10002` and path
`/api/v2/telemetry/stream-<tail>`; the gateway already routes it. Use `alpn=h2`
and `fp=chrome` on the client. Number it `Monster2`.

### Login and logging

The panel login defaults to `admin` / `admin` — change it in the console. The panel
address is a fixed strong path (`monster-admin-9x2k7q` unless you set
`PANEL_SECRET_PATH`) and is never printed to the platform log; the deploy log stays
minimal.

## ➡️ Next Step: Accessing the Panel & Generating Configs

Congratulations! Your server is up and running.  
To log into your monster-panel dashboard, secure your credentials, build your Inbound, and connect your phone/PC apps, proceed to the detailed guide below:

👉 **[⚡ Client Configuration & Inbound Setup Guide (CONFIG_GUIDE.en.md)](CONFIG_GUIDE.en.md)**
