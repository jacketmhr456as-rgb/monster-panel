# ⚡ Client Configuration & Inbound Setup Guide

This beginner-friendly guide walks you step-by-step through logging into your **monster-panel** panel on Railway, creating your first **VLESS** inbound configuration, and connecting using VPN client applications (v2rayN, V2Box, Sing-box, Streisand, Nekobox, Shadowrocket).

[🇮🇷 نسخه فارسی (Persian Version)](CONFIG_GUIDE.md) | [🏠 Back to Main README](README.en.md)

---

## 🎯 Quick Roadmap (3 Simple Steps)

1. **Step 1:** Access the admin panel & change default password
2. **Step 2:** Create an Inbound in monster-panel with the correct settings
3. **Step 3:** Format and import the final connection link into your client app

---

### 🔹 Step 1: Access the Admin Panel & Secure Credentials

1. Open your web browser and navigate to your panel URL:
   ```text
   https://<YOUR_RAILWAY_DOMAIN>/<PANEL_SECRET_PATH>/
   ```
   > 💡 **Example**: If your domain is `personal-cloud-app-production-xxxx.up.railway.app` and your `PANEL_SECRET_PATH` variable was set to `admin-hub`, go to:  
   > `https://personal-cloud-app-production-xxxx.up.railway.app/admin-hub/`

2. Default initial login credentials:
   - **Username:** your `MONSTER_ADMIN_USER` from the Variables tab (default `admin`)
   - **Password:** your `MONSTER_ADMIN_PASS` from the Variables tab (default `admin`)

3. **Secure Your Account (Required):**  
   Immediately after logging in, navigate to **Panel Settings** in the sidebar, change both the username and password to secure credentials, and save.

---

### 🔹 Step 2: Create Your First Inbound in the Panel

1. From the dashboard sidebar, click on **Inbounds**.
2. Click the blue **+ Add Inbound** button.
3. Fill in the fields exactly as shown in this table:

| Field | Exact Value | Plain English Explanation |
| :--- | :--- | :--- |
| **Remark** | `Railway-VLESS` | Any descriptive name for this config |
| **Protocol** | `vless` | The fast, secure VLESS protocol |
| **Listening IP** | `0.0.0.0` | Leave default |
| **Port** | `10001` | ⚠️ **Must be `10001`** (Nginx internally routes proxy traffic to this port) |
| **Network / Transmission** | `ws` (or WebSocket) | Needed for HTTP/WebSocket reverse proxy tunneling |
| **Path** | `/api/v2/telemetry/socket-<tail>?ed=2560` | ⚠️ **Your `WS_SECRET_PATH` with a leading `/` and the `?ed=2560` early-data suffix** |
| **Security** | `none` | ⚠️ Keep `none` inside panel (Railway automatically terminates SSL/TLS) |
| **Client UUID** | Click generate button | Unique identifier for your client |

4. Click **Save** or **Create**.

---

### 🔹 Step 3: Format and Import Your Connection Link

> 💡 **Why adapt the link?**  
> monster-panel exports links with internal port `10001` and `security=none`. Because connections through Railway are edge-proxied, you must connect over **Port 443 with TLS enabled**.

#### 🚀 Method 1: Fast Link Template (Recommended)

1. Under the **Inbounds** table, click on your inbound row / QR icon and copy your **Client UUID**.
2. Fill your details into this ready-to-use template:
   ```text
   vless://<YOUR_UUID>@<YOUR_RAILWAY_DOMAIN>:443?type=ws&security=tls&sni=<YOUR_RAILWAY_DOMAIN>&host=<YOUR_RAILWAY_DOMAIN>&path=%2Fapi%2Fv2%2Fstream#Railway-VLESS
   ```
3. **Example with real values**:
   ```text
   vless://7787bf6b-21b2-474f-9a12-684debdaaedb@personal-cloud-app-production-2d7f.up.railway.app:443?type=ws&security=tls&sni=personal-cloud-app-production-2d7f.up.railway.app&host=personal-cloud-app-production-2d7f.up.railway.app&path=%2Fapi%2Fv2%2Fstream#Railway-VLESS
   ```
4. Copy the entire string and use **Import from Clipboard** in your client app (v2rayN, V2Box, Sing-box, Streisand, Nekobox, Shadowrocket) to connect!

---

#### 📱 Method 2: Manual Client App Settings

If entering each setting field manually in your VPN software:

| Client App Setting | Required Value |
| :--- | :--- |
| **Protocol** | `VLESS` |
| **Server / Address / Host** | Your Railway domain (e.g. `personal-cloud-app-production-2d7f.up.railway.app`) |
| **Port** | `443` |
| **User ID / UUID** | The Client UUID generated in your panel |
| **Encryption** | `none` |
| **Transport / Network** | `ws` (WebSocket) |
| **WebSocket Path** | `/api/v2/stream` (or your chosen `WS_SECRET_PATH`) |
| **Host Header** | Your Railway domain |
| **TLS / Security** | **Enabled (TLS)** |
| **SNI / Server Name** | Your Railway domain |
