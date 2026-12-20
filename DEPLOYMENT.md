# 🚀 راهنمای جامع و گام‌به‌گام راه‌اندازی در Railway

این راهنما برای **کاربران عادی** تهیه شده تا بتوانند بدون نیاز به دانش فنی پیچیده، پنل مدیریت پروکسی **monster-panel** را به همراه سایت استتار (پوسته فریبنده) روی **Railway** صفر تا صد بالا بیاورند.

[🇬🇧 English Version](DEPLOYMENT.en.md) | [🏠 بازگشت به صفحه اصلی README](README.md)

---

## 🎯 نقشه راه (در ۵ دقیقه چه کارهایی انجام می‌دهیم؟)

1. **گام ۱:** کپی کردن پروژه در گیت‌هاب شما (Fork)
2. **گام ۲:** ساخت پروژه جدید در Railway و اتصال به گیت‌هاب
3. **گام ۳:** تنظیم آدرس‌های محرمانه (متغیرهای محیطی)
4. **گام ۴:** ساخت هارد دیسک دائمی (Volume) برای حفظ کاربران و تنظیمات
5. **گام ۵:** گرفتن دامنه اختصاصی رایگان و تست سایت
6. **گام بعدی:** ورود به پنل و ساخت کانفیگ اتصال

---

### 🔹 گام ۱: آماده‌سازی پروژه در GitHub

1. وارد حساب کاربری خود در [GitHub.com](https://github.com) شوید.
2. همین مخزن را با زدن دکمه **Fork** (گوشه سمت راست بالا) به اکانت خود کپی کنید.
3. 💡 **نکته امنیتی و استتار:** در بخش **Repository name**، نام مخزن را به یک نام عادی و بی‌خطر (مثل `my-cloud-portfolio`، `notes-app`، `personal-docs` و...) تغییر دهید تا هیچ کلمه‌ای مثل `vpn` یا `monster-panel` در نام پروژه و دامنه وجود نداشته باشد و توسط ربات‌ها شناسایی نشود.
4. دکمه **Create fork** را بزنید.

---

### 🔹 گام ۲: شروع ساخت پروژه در Railway

1. وارد سایت [railway.app](https://railway.app) شوید و با اکانت گیت‌هاب خود لاگین کنید.
2. دکمه بنفش **+ New Project** را بزنید.
3. گزینه **Deploy from GitHub repo** را انتخاب کنید.
4. ریپازیتوری که در گام ۱ فورک کرده بودید را انتخاب نمایید.
5. دکمه **Deploy Now** را بزنید.

---

### 🔹 گام ۳: تنظیم کدهای محرمانه و نام پنل (Variables)

برای اینکه امنیت پنل شما حفظ شود و ترافیک فیلتر نشود، باید مسیرهای دلخواه مخفی برای پنل و اتصال تعریف کنید:

1. در صفحه پروژه روی جعبه (Card) سرویس خود کلیک کنید.
2. از منوی بالا به تب **Variables** بروید.
3. روی **+ New Variable** کلیک کنید و ۳ متغیر زیر را دانه به دانه اضافه کنید:

| نام متغیر (Variable Name) | مقدار پیشنهادی (Value) | کاربرد به زبان ساده |
| :--- | :--- | :--- |
| `PANEL_SECRET_PATH` | `admin-hub` | آدرس مخفی ورود به پنل ادمین (مثال: `my-panel`) |
| `MODE` | `normal` | `normal` / `daily` / `critical` / `killed` operating mode |
| `USER_RATE` | `5m` | per-connection rate limit on the realtime path |
| `EGRESS_DAILY_LIMIT` | `50GB` | bytes before the realtime path goes 503 |
| `EGRESS_CRITICAL_LIMIT` | `100GB` | bytes before the whole site goes 503 |
| `MONSTER_KILL_SECRET` | empty | secret for the kill / revive endpoints |
| `MONSTER_ALERT_WEBHOOK` | empty | webhook for the 300 s monitoring snapshot |
| `WS_SECRET_PATH` | `api/v2/stream` | مسیر رمزشده رد و بدل ترافیک VPN |
| `PANEL_DOMAIN` | auto | public domain of the service (Railway sets `RAILWAY_PUBLIC_DOMAIN` by itself) |
| `MONSTER_ADMIN_USER` | `admin` | your panel login (set this and the password so `admin/admin` is not the real login) |
| `MONSTER_ADMIN_PASS` | `admin` | your panel password (strong, 12+ chars) |
| `TZ` | `Asia/Tehran` | تنظیم ساعت دقیق ایران برای گزارش‌ها و لاگ‌ها |

---

### 🔹 گام ۴: جلوگیری از پاک شدن اطلاعات کاربران (Volume) ⚠️ بسیار مهم

> [!IMPORTANT]
> کانتینرهای کلود مثل Railway با هر بار آپدیت ریست می‌شوند. اگر این گام را انجام ندهید، بعد از هر ریستارت کاربران و تنظیمات شما پاک خواهند شد!

1. در همان صفحه سرویس، به تب **Volumes** بروید (یا در بالای صفحه روی `+ New` و سپس `Volume` کلیک کنید).
2. در کادر **Mount Path** دقیقاً مقدار زیر را تایپ کنید:
   ```text
   /etc/monster-panel
   ```
3. دکمه **Add** یا ذخیره را بزنید.

---

### 🔹 گام ۵: ایجاد دامنه عمومی رایگان (Domain)

1. به تب **Settings** در همان سرویس بروید.
2. به سمت پایین اسکرول کنید تا به بخش **Networking** یا **Public Networking** برسید.
3. روی دکمه **Generate Domain** کلیک کنید.
4. یک دامنه رایگان با فرمت زیر به شما داده می‌شود:
   ```text
   personal-cloud-app-production-xxxx.up.railway.app
   ```
5. **تست اولیه:** روی این دامنه کلیک کنید یا آن را در تب جدید مرورگر باز کنید:
   - باید یک **وب‌سایت ابری بسیار شیک و مدرن (پوسته استتار)** را مشاهده کنید. این پوسته باعث می‌شود ربات‌های اسکنر و فیلترینگ متوجه هویت واقعی سرور نشوند.

---

## 🏗 ساختار سیستم چگونه کار می‌کند؟ (توضیح تصویری)

```
                       ┌──────────────────────────────────────────────┐
                       │     اینترنت آزاد / کاربر (Port 443 با TLS)    │
                       └──────────────────────┬───────────────────────┘
                                              │
                                              ▼
                              ┌───────────────────────────────┐
                              │  وب سرور مرکزی Nginx ($PORT)   │
                              └───────┬───────────────┬───────┘
                                      │               │
            ┌─────────────────────────┼───────────────┴─────────────────────────┐
            │ مسیر عادی: /             │ مسیر پنل: /admin-hub/                   │ مسیر تونل: /api/v2/stream
            ▼                         ▼                                         ▼
 ┌──────────────────────┐  ┌──────────────────────┐                ┌───────────────────────┐
 │ صفحه سایت ابری مدرن  │  │  داشبورد مدیریت monster-panel │                │ هسته پروتکل VLESS     │
 │ (استتار و فریب هوشمند)│  │  (پورت داخلی 2053)    │                │ (پورت داخلی 10001)    │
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

## ➡️ مرحله بعدی: ساخت اولین کانفیگ و اتصال کلاینت‌ها

تبریک! سرور و پنل شما با موفقیت آماده و مستقر شد.  
حالا برای اینکه وارد پنل شوید، یوزرنیم و پسورد را تغییر دهید، ورودی بسازید و لینک اتصال برای گوشی یا سیستم خود دریافت کنید، به راهنمای مرحله‌به‌مرحله زیر بروید:

👉 **[⚡ راهنمای ورود به پنل و ساخت کانفیگ کلاینت (CONFIG_GUIDE.md)](CONFIG_GUIDE.md)**
