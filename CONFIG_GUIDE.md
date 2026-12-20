# ⚡ راهنمای ورود به پنل و ساخت کانفیگ کلاینت

این راهنما قدم‌به‌قدم به شما آموزش می‌دهد که چطور وارد پنل **monster-panel** روی Railway شوید، اولین کانفیگ فیلترشکن **VLESS** را بسازید و لینک اتصال را در برنامه‌های گوشی یا کامپیوتر خود (v2rayN, V2Box, Sing-box, Streisand, Nekobox, Shadowrocket) فعال کنید.

[🇬🇧 English Version](CONFIG_GUIDE.en.md) | [🏠 بازگشت به صفحه اصلی README](README.md)

---

## 🎯 نقشه راه (۳ مرحله ساده)

1. **مرحله ۱:** ورود به پنل ادمین و تغییر رمز عبور
2. **مرحله ۲:** ساخت ورودی (Inbound) در پنل با مشخصات صحیح
3. **مرحله ۳:** کپی و آماده‌سازی لینک نهایی برای وارد کردن در نرم‌افزار

---

### 🔹 مرحله ۱: ورود به پنل ادمین و تغییر رمز پیش‌فرض

1. مرورگر خود را باز کنید و آدرس پنل خود را به شکل زیر وارد کنید:
   ```text
   https://<دامنه_شما>/<آدرس_مخفی_پنل>/
   ```
   > 💡 **مثال**: اگر دامنه شما `personal-cloud-app-production-xxxx.up.railway.app` باشد و در متغیرها مقدار `PANEL_SECRET_PATH` را `admin-hub` گذاشته بودید، آدرس زیر را در مرورگر باز کنید:  
   > `https://personal-cloud-app-production-xxxx.up.railway.app/admin-hub/`

2. اطلاعات ورود اولیه:
   - **نام کاربری:** همان `MONSTER_ADMIN_USER` که در متغیرها گذاشتی (پیش‌فرض `admin`)
   - **رمز عبور:** همان `MONSTER_ADMIN_PASS` که در متغیرها گذاشتی (پیش‌فرض `admin`)

3. **امنیت حساب (ضروری):**  
   بلافاصله پس از ورود، از منوی کناری به بخش **Panel Settings** بروید و نام کاربری و رمز عبور را به یک مقدار امن و شخصی تغییر دهید و ذخیره کنید.

---

### 🔹 مرحله ۲: ساخت اولین ورودی (Inbound) در پنل

1. از منوی سمت چپ داشبورد روی **Inbounds** کلیک کنید.
2. روی دکمه آبی رنگ **+ Add Inbound** کلیک کنید.
3. فیلدها را مطابق جدول زیر تنظیم نمایید:

| نام فیلد | مقدار دقیق | توضیح به زبان ساده |
| :--- | :--- | :--- |
| **Remark** | `Railway-VLESS` | یک اسم دلخواه برای کانفیگ |
| **Protocol** | `vless` | پروتکل امن و پرسرعت VLESS |
| **Listening IP** | `0.0.0.0` | بدون تغییر بماند |
| **Port** | `10001` | ⚠️ **حتماً عدد `10001` باشد** (سرور Nginx ترافیک را به این پورت هدایت می‌کند) |
| **Network / Transmission** | `ws` (یا WebSocket) | برای عبور ترافیک از شبکه وب‌سوکت |
| **Path** | `/api/v2/telemetry/socket-<tail>?ed=2560` | ⚠️ **همان `WS_SECRET_PATH` با یک `/` در ابتدا و پسونده `?ed=2560` (early data)** |
| **Security** | `none` | ⚠️ داخل پنل روی `none` باشد (چون Railway خودکار SSL دارد) |
| **Client UUID** | دکمه تولید خودکار | شناسه یکتای کاربر شماست |

4. در پایان روی دکمه **Save** یا **Create** کلیک کنید.

---

### 🔹 مرحله ۳: دریافت و آماده‌سازی لینک اتصال

> 💡 **چرا باید لینک را تنظیم کنیم؟**  
> پنل monster-panel لینک را با پورت داخلی `10001` خروجی می‌دهد. اما ارتباط شما با سرورهای ابری Railway روی پورت استاندارد و امن **443 با فعال بودن TLS** کار می‌کند.

#### 🚀 روش اول: ساخت سریع لینک نهایی (پیشنهادی)

1. روی خط اینباندی که ساختید، روی آیکون مشخصات یا QR Code کلیک کنید و مقدار **Client UUID** خود را کپی کنید.
2. قالب آماده زیر را در نظر بگیرید:
   ```text
   vless://<شناسه_UUID>@<دامنه_شما>:443?type=ws&security=tls&sni=<دامنه_شما>&host=<دامنه_شما>&path=%2Fapi%2Fv2%2Fstream#Railway-VLESS
   ```
3. به عنوان مثال اگر دامنه شما `personal-cloud-app-production-2d7f.up.railway.app` و UUID شما `7787bf6b-21b2-474f-9a12-684debdaaedb` باشد، لینک کامل این‌گونه خواهد شد:
   ```text
   vless://7787bf6b-21b2-474f-9a12-684debdaaedb@personal-cloud-app-production-2d7f.up.railway.app:443?type=ws&security=tls&sni=personal-cloud-app-production-2d7f.up.railway.app&host=personal-cloud-app-production-2d7f.up.railway.app&path=%2Fapi%2Fv2%2Fstream#Railway-VLESS
   ```
4. کل این متن را کپی کنید و در نرم‌افزار خود (v2rayN, V2Box, Sing-box, Streisand, Nekobox, Shadowrocket) گزینه **Import from Clipboard** یا **افزودن از کلیپ‌بورد** را بزنید و وصل شوید!

---

#### 📱 روش دوم: وارد کردن دستی مشخصات در نرم‌افزار

اگر می‌خواهید فیلدها را در نرم‌افزار گوشی یا ویندوز یکی‌یکی دستی پر کنید:

| نام گزینه در نرم‌افزار | مقداری که باید وارد کنید |
| :--- | :--- |
| **نوع کانفیگ / Protocol** | `VLESS` |
| **آدرس سرور / Address / Host** | دامنه Railway شما (مثلاً `personal-cloud-app-production-2d7f.up.railway.app`) |
| **پورت / Port** | `443` |
| **شناسه کاربر / User ID / UUID** | مقدار Client UUID ساخته شده در پنل |
| **رمزنگاری / Encryption** | `none` |
| **نوع شبکه / Transport / Network** | `ws` (WebSocket) |
| **مسیر وب‌سوکت / WebSocket Path** | `/api/v2/telemetry/socket-<tail>?ed=2560` (همان `WS_SECRET_PATH` با `?ed=2560`) |
| **هاست / Host Header** | دامنه Railway شما |
| **ALPN** | `h2` |
| **Fingerprint / fp** | `chrome` |
| **امنیت / TLS / Security** | **فعال (TLS)** |
| **اس‌ان‌آی / SNI / Server Name** | دامنه Railway شما |
