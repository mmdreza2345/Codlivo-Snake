<div dir="rtl">

# بازی Codlivo Snake

[English](README.md) · [دانلود](../../releases) · [مجوز Apache 2.0](LICENSE)

Codlivo Snake بازی سبک و کاملاً آفلاین برای اوبونتو، ویندوز و اندروید است. زمین نقطه‌ای، مار آبی با بخش‌های دایره‌ای و رابط سادهٔ بازی برای کنترل با صفحه‌کلید و لمس طراحی شده‌اند. توسعه‌یافته با نام تجاری CODLIVO.

## تصاویر بازی

![منوی اصلی Codlivo Snake در لینوکس](docs/screenshots/menu.png)

![بازی Codlivo Snake در لینوکس](docs/screenshots/game.png)

## بازی

- در حالت **کلاسیک** برخورد با دیواره به بازی پایان می‌دهد. در حالت **بی‌پایان** مار از لبهٔ روبه‌رو وارد می‌شود. برخورد با بدن مار در هر دو حالت بازی را تمام می‌کند.
- یکی از درجه‌های آسان، معمولی یا سخت را انتخاب کنید. هر غذا ۱۰ امتیاز دارد و سرعت مار را افزایش می‌دهد. با پرکردن همهٔ خانه‌ها برنده می‌شوید.
- امتیازها و تنظیمات روی دستگاه می‌مانند. رابط فارسی راست‌به‌چپ، رابط انگلیسی، صدا و بازخورد لرزشی اختیاری و دکمه‌های جهت لمسی در دسترس‌اند.

### کنترل‌ها

| کار | اوبونتو و ویندوز | اندروید |
| --- | --- | --- |
| حرکت | کلیدهای جهت یا WASD | کشیدن انگشت یا دکمه‌های جهت اختیاری |
| مکث یا ادامه | Space | دکمهٔ مکث یا ادامه |
| شروع دوباره | R یا دکمهٔ شروع دوباره | دکمهٔ شروع دوباره |
| بازگشت | Escape در حالت مکث و صفحهٔ نتیجه | دکمهٔ بازگشت سیستم یا برنامه |
| تمام‌صفحه | F11 یا گزینهٔ تمام‌صفحه در تنظیمات | حالت تمام‌صفحه در تنظیمات |

در حین بازی، Escape بازی را متوقف می‌کند. در اندروید، رفتن برنامه به پس‌زمینه باعث مکث بازی می‌شود.

## نصب

بستهٔ سیستم‌عامل و فایل `SHA256SUMS.txt` را از همان انتشار دریافت کنید. بسته‌های رومیزی برای x86_64 و بستهٔ اندروید برای ARM64 هستند. [انتشارها در GitHub](../../releases)

### اوبونتو

بستهٔ Debian را نصب کنید و بازی را از منوی برنامه‌ها یا ترمینال باز کنید.

</div>

```sh
sudo apt install ./codlivo-snake-linux-x64.deb
codlivo-snake
```

<div dir="rtl">

برای اجرای قابل‌حمل، همهٔ محتویات بایگانی را استخراج و فایل اجرایی را اجرا کنید. فایل بایگانی، داده‌های بازی و کتابخانه‌های همراه Flutter را دارد. کتابخانه‌های سیستمی از جمله GTK را اوبونتو تأمین می‌کند.

</div>

```sh
tar -xzf codlivo-snake-linux-x64.tar.gz
./codlivo-snake/codlivo-snake
```

<div dir="rtl">

برای افزودن بازی به منوی برنامه‌های کاربر فعلی، پس از استخراج دستور `./codlivo-snake/install.sh` را اجرا کنید.

برای بررسی فایل دریافتی در اوبونتو، دستور `sha256sum --ignore-missing -c SHA256SUMS.txt` را در پوشهٔ دانلود اجرا کنید.

### ویندوز

فایل `codlivo-snake-windows-x64-setup.exe` را اجرا کنید و مراحل نصب را پیش ببرید. برنامه برای کاربر فعلی نصب می‌شود. برای حذف، از فهرست برنامه‌های نصب‌شده در تنظیمات ویندوز استفاده کنید.

برای اجرای قابل‌حمل، همهٔ محتویات ZIP را استخراج و فایل اجرایی را از پوشهٔ استخراج‌شده باز کنید.

</div>

```powershell
Expand-Archive .\codlivo-snake-windows-x64.zip .\codlivo-snake
.\codlivo-snake\codlivo-snake.exe
```

<div dir="rtl">

در ویندوز، مقدار `Get-FileHash .\codlivo-snake-windows-x64.zip -Algorithm SHA256` را با ورودی فایل ZIP در فهرست هش‌ها مقایسه کنید.

### اندروید

در دستگاه ARM64، فایل `codlivo-snake-android-arm64.apk` را باز کنید. ممکن است اندروید از شما بخواهد به برنامه‌ای که فایل را باز کرده اجازهٔ نصب بدهید. برای نصب از رایانه می‌توانید Android Platform Tools را به کار ببرید و دستگاه فیزیکی را با USB debugging فعال وصل کنید.

</div>

```sh
adb install ./codlivo-snake-android-arm64.apk
```

<div dir="rtl">

فایل `codlivo-snake-android-arm64-test-signed.apk` با کلید توسعه برای آزمایش امضا شده است. به‌روزرسانی درجا در اندروید به کلید امضای یکسان نیاز دارد. برای جایگزینی برنامه با نسخه‌ای با کلید دیگر معمولاً باید برنامهٔ نصب‌شده را حذف کنید. حذف برنامه، داده‌های ذخیره‌شدهٔ آن را پاک می‌کند.

## راه‌اندازی محیط توسعه

از منوی **Code** در GitHub مخزن را کلون کنید و وارد پوشهٔ پروژه شوید. Flutter 3.44.0 را که در گردش‌های کاری GitHub استفاده می‌شود نصب کنید. این نسخه شامل Dart 3.12 است. اجرای نخست، بسته‌های Dart و ابزارهای سیستم‌عامل را دریافت می‌کند. [راهنمای نصب Flutter](https://docs.flutter.dev/get-started/install) · [پیکربندی CI](.github/workflows/ci.yml)

</div>

```sh
flutter doctor -v
flutter pub get
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test
```

<div dir="rtl">

### ساخت برای اوبونتو

بسته‌های مورد نیاز برای ساخت برنامهٔ رومیزی را نصب کنید.

</div>

```sh
sudo apt update
sudo apt install clang cmake ninja-build pkg-config libgtk-3-dev libstdc++-12-dev
flutter run -d linux
```

<div dir="rtl">

روی دستگاه کم‌حافظه، ابزارهای توسعهٔ دیگر را هنگام ساخت ببندید و در صورت کمبود حافظه، تعداد پردازش‌های Ninja را محدود کنید. اگر دانلود بسته‌ها در شبکه محدود است، حافظهٔ نهان Flutter و بسته‌های Pub و اوبونتو را از یک رایانهٔ متصل و مجاز یا مخزن آینهٔ مورد تأیید تهیه کنید. پس از کامل‌شدن حافظهٔ نهان Pub، دستور `flutter pub get --offline` قابل استفاده است. گزینهٔ `--no-pub` در ساخت بعدی از دریافت دوبارهٔ وابستگی‌ها جلوگیری می‌کند.

</div>

```sh
flutter precache --linux
flutter build linux --release --no-pub
./scripts/package-linux.sh build/linux/x64/release/bundle dist
```

<div dir="rtl">

اگر پس از پیکربندی CMake فرایند ساخت بومی به‌دلیل کمبود حافظه متوقف شد، دستور `ninja -j2 -C build/linux/x64/release install` ساخت موجود را با دو پردازش ادامه می‌دهد.

### ساخت برای ویندوز

در ویندوز، Visual Studio را با مجموعهٔ **Desktop development with C++** نصب کنید. برای تولید فایل نصب، Inno Setup 6.3 یا بالاتر را نصب کنید. دستورها را در PowerShell از پوشهٔ پروژه اجرا کنید.

</div>

```powershell
flutter run -d windows
flutter build windows --release
.\scripts\package-windows.ps1 -BundleDirectory build\windows\x64\runner\Release -OutputDirectory dist
```

<div dir="rtl">

### ساخت برای اندروید

Android SDK، Android Platform Tools و JDK 17 را نصب کنید. دستور `flutter doctor --android-licenses` را اجرا و موارد گزارش‌شده در `flutter doctor -v` را بررسی کنید. می‌توانید دستگاه فیزیکی را با USB debugging فعال به رایانه وصل کنید و از حافظه و فضای مورد نیاز شبیه‌ساز صرف‌نظر کنید.

</div>

```sh
flutter devices
flutter run
flutter build apk --release --split-per-abi --target-platform android-arm64
```

<div dir="rtl">

فایل APK معماری ARM64 در مسیر `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` قرار می‌گیرد. برای امضای انتشار، هر چهار متغیر امضا را تنظیم کنید. [راهنمای انتشار](docs/releasing.md)

## ساختار پروژه

| مسیر | مسئولیت |
| --- | --- |
| `lib/game/engine/` و `lib/game/models/` | شبیه‌سازی شبکه، قوانین و وضعیت بازی |
| `lib/game/input/` و `lib/game/rendering/` | دریافت ورودی و ترسیم زمین بازی |
| `lib/app/`، `lib/screens/` و `lib/widgets/` | برنامه و رابط Flutter |
| `lib/services/` و `lib/localization/` | تنظیمات محلی، یکپارچگی با سیستم و ترجمه‌ها |
| `android/`، `linux/` و `windows/` | اجراکننده‌های بومی |
| `test/` و `integration_test/` | آزمون‌های خودکار |
| `scripts/` و `.github/workflows/` | بسته‌بندی بومی و انتشار خودکار |

## مشارکت

برای تغییرات مهم ابتدا یک Issue باز کنید. پیش از ارسال Pull Request، بررسی‌های بخش توسعه را اجرا کنید. [راهنمای مشارکت](CONTRIBUTING.md) · [آیین رفتار](CODE_OF_CONDUCT.md) · [گزارش امنیتی](SECURITY.md) · [حریم خصوصی](PRIVACY.md)

## مجوز و انتساب

حق نشر ۲۰۲۶ CODLIVO. مجوز Apache 2.0 استفادهٔ تجاری، تغییر و بازتوزیع را با رعایت شرایط مجوز مجاز می‌داند. بخش ۶ استفاده از نام‌ها و نشان‌های تجاری CODLIVO را به مواردی مانند توضیح منشأ اثر و بازنشر NOTICE محدود می‌کند. [مجوز](LICENSE) · [NOTICE](NOTICE) · [انتساب وابستگی‌ها](docs/third-party.md)

ساخته‌شده با اشتیاق به‌دست CODLIVO.

</div>
