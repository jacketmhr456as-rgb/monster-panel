<div align="center">

# ⚡ Monster Panel
### 🎭 Effortless monster-panel deploy on Railway with ultra-stealth decoy camouflage

<p align="center">
  <img src="https://img.shields.io/badge/Railway-Ready-0B0D0E?style=for-the-badge&logo=railway&logoColor=white" alt="Railway Ready" />
  <img src="https://img.shields.io/badge/Monster-Panel-blue?style=for-the-badge&logo=xray&logoColor=white" alt="monster-panel" />
  <img src="https://img.shields.io/badge/Camouflage-Stealth%20100%25-success?style=for-the-badge&logo=shield" alt="Camouflage" />
  <img src="https://img.shields.io/badge/Nginx-Multiplexer-009639?style=for-the-badge&logo=nginx&logoColor=white" alt="Nginx" />
</p>

<p align="center">
  <b>Deploy MHSanaei's monster-panel panel on Railway in minutes with zero manual server hassle!</b><br>
  🛡️ <i>Includes an AI-Cloud decoy frontend and dynamic reverse proxy multiplexing to mask proxy traffic against active probes and censorship.</i>
</p>

[🇮🇷 نسخه فارسی (Persian)](README.md) • [🚀 Quick Deployment Guide](DEPLOYMENT.en.md) • [⚡ Client Setup Guide](CONFIG_GUIDE.en.md)

<br><br>

<img src="Screenshot.webp" alt="Aether Cloud Screenshot" width="85%" style="border-radius: 10px; box-shadow: 0 8px 24px rgba(0,0,0,0.2);" />

---
</div>

## 💡 What makes this special?

Running Xray and monster-panel on PaaS platforms (like Railway) is notoriously tricky due to single dynamic port (`$PORT`) constraints and HTTP/WebSocket-only ingress.

**This project solves it elegantly:**
1. **Full monster-panel Panel**: Pre-configured and running smoothly in a Railway container.
2. **Stealth Decoy Camouflage**: Anyone hitting your public domain directly sees a high-tech cloud startup landing page. Zero proxy fingerprints exposed.
3. **Single-Port Multiplexing**: Nginx intelligently routes normal web traffic, the secret admin panel, and high-speed VLESS WebSocket tunnels through Railway's single HTTPS port.

---

## 🧭 Step-by-Step Guides

<table>
  <tr>
    <td width="50%" align="center">
      <a href="DEPLOYMENT.en.md">
        <h3>🚀 Railway Deployment Guide</h3>
        <p>Complete walkthrough for deploying the container, full architecture diagram, configuring env vars, and mounting persistent storage.</p>
      </a>
    </td>
    <td width="50%" align="center">
      <a href="CONFIG_GUIDE.en.md">
        <h3>⚡ Client Configuration Guide</h3>
        <p>Creating VLESS inbounds in monster-panel and configuring v2rayN, V2Box, Sing-box, etc.</p>
      </a>
    </td>
  </tr>
</table>

---

## ✨ Key Features

- 🎯 **No VPS Required**: Runs seamlessly on Railway's managed cloud infrastructure.
- 🛡️ **100% Camouflage**: Decoy landing page safeguards your server domain from automated blocking.
- ⚡ **Full monster-panel Management**: Bandwidth metrics, multi-user accounts, subscription links, and QR codes.
- 🔄 **Persistent Storage**: Persistent Volume support guarantees accounts survive reboots.
- 🚀 **Zero-Fuss Setup**: Fully automated container startup with dynamic port mapping.

---

## 🛠 FAQs & Tips

> [!TIP]
> **Seeing the decoy startup page instead of the panel?**  
> That's the camouflage working! To open your admin dashboard, append your secret path with a trailing slash:  
> `https://your-domain.up.railway.app/admin-hub/`

> [!IMPORTANT]
> **Client Connection Issues (V2Box / v2rayN):**
> 1. Inbound port in monster-panel **must** be set to `10001`.
> 2. WebSocket `Path` in your client must match `WS_SECRET_PATH` exactly.
> 3. Connect via port `443` with `TLS` enabled and `SNI` set to your Railway domain.

