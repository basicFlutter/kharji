<div dir="rtl">

# VoiceExpense (خرجی) 🎙️💸

**اپلیکیشن هوشمند ثبت خرج‌ومخارج روزانه به زبان فارسی با ویس و متن (بدون نیاز به تبدیل صدا به متن میانی)**

`VoiceExpense` یک اپلیکیشن موبایل مدرن با **Flutter** است که به جای فرم‌های طولانی و وقت‌گیر، فقط با یک جمله صوتی یا متنی محاوره‌ای (مثلاً: *«دویست و پنجاه تومن قهوه و چهارصد تومن بنزین زدم»*) هزینه‌های شما را استخراج، به **تومان** استانداردسازی و دسته‌بندی می‌کند.

فایل صوتی ضبط‌شده **مستقیماً** (بدون سرویس‌های واسط مثل Whisper یا STT گوشی) به مدل هوش مصنوعی چندرسانه‌ای (**Gemini Direct** یا **OpenRouter**) ارسال می‌شود تا چند هزینه هم‌زمان با دقت بالا استخراج شوند.

---

## ✨ امکانات کلیدی

- **ثبت مستقیم با ویس فارسی (`Native Audio AI`):** ضبط سبک با فرمت `m4a` (AAC تک‌کاناله) و ارسال مستقیم به مدل چندرسانه‌ای.
- **ثبت سریع با متن آزاد:** تایپ محاوره‌ای یک یا چند خرج در یک پیام.
- **استخراج هم‌زمان چند تراکنش:** تشخیص خودکار عنوان، مبلغ به تومان و دسته‌بندی در یک درخواست.
- **شیت تایید و ویرایش سریع:** بررسی، اصلاح عنوان/مبلغ/دسته یا حذف ردیف‌ها پیش از ذخیره نهایی در دیتابیس.
- **داشبورد تحلیلی مدرن (RTL & Dark Mode):**
  - کارت خلاصه ماهانه (بر اساس ماه شمسی)، خرج امروز و بیشترین دسته پرهزینه
  - نمودار دایره‌ای (**Donut Chart**) سهم دسته‌بندی‌ها با `fl_chart`
  - لیست تراکنش‌ها با فونت **Vazirmatn**، اعداد فارسی و قابلیت **Swipe-to-Delete**
- **ذخیره‌سازی کاملاً آفلاین:** نگهداری تراکنش‌ها در **SQLite** (`sqflite`) و تنظیمات روی دستگاه (`shared_preferences`).
- **مدیریت کامل خطاها (Edge Cases):**
  - هدایت خودکار به تنظیمات در صورت خالی بودن `API Key`
  - پیام واضح در صورت نبود مجوز میکروفون همراه با دکمه باز کردن تنظیمات گوشی
  - جلوگیری از ارسال ویس‌های کمتر از ۱ ثانیه یا بدون صدا
  - نگهداری فایل صوتی موقت در زمان قطع اینترنت و ارائه دکمه **«تلاش مجدد»** بدون نیاز به ضبط دوباره

---

## 🧱 معماری و تکنولوژی‌ها

پروژه با معماری لایه‌ای (**Clean Architecture**) و بدون وابستگی به `build_runner` پیاده‌سازی شده است:

- **Framework:** Flutter (Dart `^3.10.8`)
- **State Management:** `provider` (`ChangeNotifier` + `MultiProvider`)
- **Error Handling:** الگوی `Result<T>` (`Success` / `Error`) و کلاس‌های `Failure`
- **Local Database:** `sqflite` + `path`
- **Local Settings:** `shared_preferences`
- **Audio Recording:** `record` + `path_provider`
- **AI & Networking:** `http` (پشتیبانی از Gemini `generateContent` و OpenRouter `chat/completions`)
- **UI & Charts:** `fl_chart`، `google_fonts` (`Vazirmatn`)، `intl`

### ساختار پوشه‌های اصلی

</div>

```text
lib/
├── core/
│   ├── error/                  # Failure و Result<T>
│   ├── theme/                  # AppColors و AppTheme (Dark Mode)
│   ├── utils/                  # PersianFormatter (اعداد، تومان، تاریخ شمسی)
│   └── widgets/                # ویجت‌های مشترک (AppGlassCard, AppPrimaryButton, ...)
├── features/expenses/
│   ├── data/
│   │   ├── datasources/        # SQLite، SharedPreferences، AudioRecorder و API
│   │   ├── models/             # ExpenseModel (پارس JSON و Map دیتابیس)
│   │   └── repositories/       # پیاده‌سازی Repositoryها
│   ├── domain/
│   │   ├── entities/           # Expense، ExpenseCategory، AiSettings
│   │   └── repositories/       # قراردادهای انتزاعی
│   └── presentation/
│       ├── pages/              # HomePage
│       ├── providers/          # ExpenseProvider و SettingsProvider
│       └── widgets/            # HeroCard، DonutChart، BottomDock، ReviewSheet، SettingsSheet
└── main.dart                   # نقطه شروع و تنظیم MultiProvider + RTL
```

<div dir="rtl">

---

## 🚀 راهنمای نصب تا اجرا (Step-by-Step)

### ۱. پیش‌نیازها
- نصب بودن **Flutter SDK** (نسخه سازگار با Dart `^3.10.8`)
- **Android Studio** (برای امولاتور اندروید یا ابزارهای Build) یا یک گوشی اندروید/iOS واقعی با USB Debugging فعال
- یک کلید API از **Google AI Studio (Gemini)** یا **OpenRouter**

برای اطمینان از آماده بودن محیط Flutter دستور زیر را بزنید:

</div>

```bash
flutter doctor
```

<div dir="rtl">

### ۲. دریافت کد و نصب پکیج‌ها

</div>

```bash
git clone <repository-url>
cd kharji
flutter pub get
```

<div dir="rtl">

> **نکته برای کاربران داخل ایران:** در فایل‌های Gradle اندروید (`android/settings.gradle.kts` و `android/build.gradle.kts`) مخزن آینه `maven.myket.ir` به‌صورت پیش‌فرض تنظیم شده تا دانلود وابستگی‌های اندروید با خطای تحریم مواجه نشود.

### ۳. اجرای اپلیکیشن روی گوشی یا امولاتور

ابتدا امولاتور را روشن کنید یا گوشی را متصل کنید، سپس:

</div>

```bash
flutter run
```

<div dir="rtl">

### ۴. راه‌اندازی اولیه داخل برنامه (تنظیم API Key)

1. پس از بالا آمدن اپ، در گوشه بالای صفحه روی آیکون **چرخ‌دنده (تنظیمات)** بزنید.
2. سرویس‌دهنده مورد نظر (**Gemini Direct** یا **OpenRouter**) را انتخاب کنید.
   - مدل پیش‌فرض برای Gemini Direct: `gemini-2.5-flash`
   - مدل پیش‌فرض برای OpenRouter: `google/gemini-2.5-flash`
3. کلید **API Key** خود را وارد کرده و دکمه **«ذخیره تنظیمات»** را بزنید.
4. اکنون می‌توانید دکمه **میکروفون** را بزنید (مجوز میکروفون را تایید کنید) و خرج‌های خود را بگویید، یا در کادر پایین تایپ و ارسال کنید.

---

## 🧪 دستورات تست و بررسی کیفیت کد

برای اطمینان از سلامت کد، اجرای تمام تست‌های واحد/ویجت و ساخت فایل نصبی دیباگ:

</div>

```bash
# بررسی استاتیک کد و قوانین Lint
flutter analyze

# اجرای تمام تست‌های واحد و ویجت
flutter test

# ساخت فایل APK دیباگ اندروید
flutter build apk --debug
```

<div dir="rtl">

---

## 📂 دسته‌بندی‌های پشتیبانی‌شده

| دسته | ایموجی | رنگ شاخص |
| :--- | :---: | :--- |
| خوراک | ☕ | زمردی (`#10B981`) |
| حمل‌ونقل | ⛽ | کهربایی (`#F59E0B`) |
| خرید | 🛍️ | فیروزه‌ای (`#06B6D4`) |
| قبوض و خانه | 🏠 | بنفش (`#A855F7`) |
| سلامت | 💊 | رز (`#F43F5E`) |
| تفریح | 🎬 | آبی (`#3B82F6`) |
| سایر | 📌 | خاکستری (`#94A3B8`) |

</div>
