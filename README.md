<div align="center">

# ⚡ Monster Panel
### 🎭 راه‌اندازی بدون دردسر پنل monster-panel روی Railway + پوسته استتار فوق‌هوشمند (Decoy)

<p align="center">
  <img src="https://img.shields.io/badge/Railway-Ready-0B0D0E?style=for-the-badge&logo=railway&logoColor=white" alt="Railway Ready" />
  <img src="https://img.shields.io/badge/Monster-Panel-blue?style=for-the-badge&logo=xray&logoColor=white" alt="monster-panel" />
  <img src="https://img.shields.io/badge/Camouflage-Stealth%20100%25-success?style=for-the-badge&logo=shield" alt="Camouflage" />
  <img src="https://img.shields.io/badge/Nginx-Multiplexer-009639?style=for-the-badge&logo=nginx&logoColor=white" alt="Nginx" />
</p>

<p align="center">
  <b>پنل سنایی (monster-panel) رو فقط با چند کلیک و بدون دردسر کانفیگ دستی سرور روی Railway بالا بیارید!</b><br>
  🛡️ <i>به همراه سایت صوری هوشمند و مخفی‌سازی کامل ترافیک برای جلوگیری از فیلترینگ و اسکن‌های ربات‌ها</i>
</p>

[🇬🇧 English Documentation](README.en.md) • [🚀 راهنمای راه‌اندازی سریع](DEPLOYMENT.md) • [⚡ ساخت کانفیگ و اتصال](CONFIG_GUIDE.md)

<br><br>

<img src="Screenshot.webp" alt="Aether Cloud Screenshot" width="85%" style="border-radius: 10px; box-shadow: 0 8px 24px rgba(0,0,0,0.2);" />

---
</div>

## 💡 این پروژه دقیقاً چه‌کار می‌کنه؟

راه‌اندازی Xray و پنل‌های مدیریت مثل monster-panel روی سرورهای PaaS/ابری (مثل Railway) همیشه دردسرساز بوده؛ چون این سرویس‌ها **فقط یک پورت داینامیک (`$PORT`)** در اختیارتون می‌ذارن و پورت‌های دلخواه باز نمی‌شن! 

**این پروژه با یک تیر سه نشون می‌زنه:**
1. **پنل مدیریت monster-panel سنایی** رو به‌صورت کانتینری و یکپارچه روی Railway ران می‌کنه.
2. **پوسته استتار (Decoy Camouflage)**: هر کی دامنه شما رو مستقیم باز کنه یا اسکنرهای شبکه بهش سر بزنن، یک سایت شرکتی و مدرن ابری می‌بینن! هیچ اثری از پنل یا پروکسی نیست.
3. **تسهیم هوشمند ترافیک (Traffic Multiplexing)**: از همون تک‌پورت HTTPS هم برای سایت استتار، هم پنل ادمین (در یک مسیر مخفی) و هم تانل کانفیگ‌های VLESS WebSocket استفاده می‌کنه!

---

## 🧭 مستندات و راهنماهای گام‌به‌گام

<table>
  <tr>
    <td width="50%" align="center">
      <a href="DEPLOYMENT.md">
        <h3>🚀 راهنمای استقرار روی Railway</h3>
        <p>آموزش تصویری ۰ تا ۱۰۰ ساخت پروژه، دیاگرام کامل معماری، تنظیم متغیرها و اتصال Volume</p>
      </a>
    </td>
    <td width="50%" align="center">
      <a href="CONFIG_GUIDE.md">
        <h3>⚡ راهنمای ساخت کانفیگ و اتصال</h3>
        <p>تنظیم Inbound در پنل سنایی، گرفتن لینک اتصال VLESS و اتصال v2rayN ،V2Box ،Sing-box و ...</p>
      </a>
    </td>
  </tr>
</table>

---

## ✨ ویژگی‌های برجسته

- 🎯 **بدون نیاز به سرور مجازی (VPS)**: اجرا روی هاست ابری رایگان/نیمه‌رایگان Railway.
- 🛡️ **استتار ۱۰۰٪ ضد فیلترینگ**: ظاهر کاملاً طبیعی یک استارتاپ ابری های‌تک؛ جلوگیری از شناسایی و مسدود شدن دامنه.
- ⚡ **هسته قدرتمند Xray (monster-panel)**: کنترل نامحدود کاربران، مشاهده مصرف حجم، تولید QR Code و لینک سابسکریپشن.
- 🔄 **پایداری داده‌ها (Persistent Volume)**: اکانت‌ها و تنظیمات بعد از هر ری‌استارت سرور کاملاً حفظ می‌شوند.
- 🚀 **نصب فوق‌العاده سریع**: بدون درگیری با ترمینال و لینوکس، فقط با تنظیم چند متغیر ساده!

---

## 🛠 رفع ابهام و سوالات متداول

> [!TIP]
> **چرا وقتی دامنه‌ام رو باز می‌کنم یه سایت خارجی میاد و پنل نیست؟**  
> این دقیقاً همون قابلیت استتار (Decoy) ماست! برای ورود به پنل، مسیر مخفی‌تون رو ته آدرس اضافه کنید (با اسلش در آخر):  
> `https://your-domain.up.railway.app/admin-hub/`

> [!IMPORTANT]
> **نکات کلیدی برای اتصال کانفیگ در کلاینت (V2Box / v2rayN):**
> 1. پورت ورودی در پنل monster-panel حتماً باید روی **`10001`** تنظیم شده باشد.
> 2. مسیر وب‌سوکت (Path) در کانفیگ دقیقاً باید با `WS_SECRET_PATH` شما یکسان باشد.
> 3. پورت اتصال کلاینت باید **`443`** همراه با فعال بودن **TLS** و **SNI** دامنه شما باشد.

