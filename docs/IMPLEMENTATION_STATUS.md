# Makon24 — implementatsiya holati

Oxirgi yangilanish: 2026-12-11

| Bosqich | Holat | Tekshiruv |
|---|---|---|
| 0. Audit, git baseline, DB zaxira | ✅ | `git init` + stage (commit qilinmagan); `backend/makon24-backend/db-backups/makon24_db_2026-12-11_before_changes.sql` |
| 1. Reja | ✅ | `docs/IMPLEMENTATION_PLAN.md` |
| 2. Backend | ✅ | `mvnw test` → 19/19; real MySQL'da Flyway V2 + E2E smoke |
| 3. Flutter | ✅ | `flutter analyze` → 0 error/warning; `flutter test` → 22/22 |
| 4. Integratsiya | ✅ (telefon qo'lda sinovi qoldi) | Backend↔MySQL to'liq; web build + CORS tekshirildi; emulator/telefonda qo'lda sinov — foydalanuvchida |
| 5. Hujjatlar | ✅ | README, docs/API.md, .env.example, application-local.properties.example |

## Boshlang'ich (baseline) holat
- Backend: `mvnw test` → BUILD SUCCESS (1 test). Jonli: `GET /api/properties` → 403 (aslida `LocalDateTime` Jackson xatosi, `/error` yopiq bo'lgani uchun 403 bo'lib ko'ringan).
- Flutter: `flutter analyze` → 13 xabar (1 warning). Testlar yo'q. Statik demo e'lonlar va Unsplash fallback rasmi bor edi.

## Sinov natijalari
### Backend
- `./mvnw test` (H2, MySQL rejimi): **19/19 o'tdi** — Auth 6, Property 9, Favorite+Inquiry 3, contextLoads 1.
- Real MySQL (8081 portda jar): Flyway `baseline` v1 + `V2` qo'llandi, Hibernate `validate` o'tdi, mavjud ma'lumotlar saqlandi (3 e'lon, 4 rasm).
- Real bazada E2E: ro'yxat (tokensiz), `10.0.2.2` host bilan rasm URL, rasm yuklash (magic-bytes), ro'yxat va tafsilotda bir xil rasm URL, sevimli qo'shish, murojaat yuborish → egada ko'rinishi → ANSWERED + javob → yuboruvchida ko'rinishi, begona foydalanuvchi o'chira olmasligi (403), xarita, egasi o'chirganda rasm/sevimli/murojaatlar tozalanishi.
- CORS: `Origin: http://localhost:5555` preflight → 200, `Access-Control-Allow-Origin` qaytdi.

### Flutter
- `flutter analyze`: faqat 18 ta info — `package:flutter/material.dart is deprecated` (Flutter 3.50 o'zgarishi; `material_ui`ga o'tish alohida ish, aralashtirish Theme'ni buzadi).
- `flutter test`: **22/22** (modellar, `resolveMediaUrl`, filtrlar, formatlash, `ApiException`, karta placeholder, Error/Empty view, login validatsiyasi).
- `flutter build web` → ✅; headless Chrome'da login ekrani xatosiz chizildi.
- `flutter build apk --debug` → ✅ `build/app/outputs/flutter-apk/app-debug.apk`.

## TZ qabul mezonlari (11-bo'lim)
| # | Mezon | Holat |
|---|---|---|
| 1 | Android build | ✅ APK build; emulator/telefonda ishga tushirish — foydalanuvchida |
| 2 | Register/login/logout | ✅ backend testlar + UI |
| 3 | E'lonlar MySQL'dan, demo yo'q | ✅ |
| 4 | Qidiruv/filtr | ✅ server tomonida (Specification) |
| 5 | Tafsilot | ✅ |
| 6 | Yaratish, rasm, tahrir, o'chirish | ✅ |
| 7 | Rasm karta va tafsilotda | ✅ (rasmsiz e'londa "Rasm yo'q" placeholder) |
| 8 | Faqat ega tahrirlaydi | ✅ (403 tekshirildi) |
| 9 | Sevimlilar serverda | ✅ |
| 10 | Murojaatlar + holat | ✅ |
| 11 | Xarita, ruxsatsiz ham ishlaydi | ✅ (OSM, API kalit kerak emas) |
| 12 | Profil, navigatsiya, logout | ✅ |
| 13 | Loading/empty/error/retry | ✅ |
| 14 | Build/test/analyze | ✅ |
| 15 | Web build | ✅ |
| 16 | Hujjatlar | ✅ |

## Foydalanuvchi bajarishi kerak bo'lgan ishlar
1. ~~8080 portdagi VS Code backendini qayta ishga tushirish~~ — ✅ bajarildi (2026-12-11 01:53, yangi kod ishlayapti).
2. Android emulator (AVD) yaratish yoki telefonni ulash va `flutter run` bilan qo'lda sinash. Telefon uchun `--dart-define=API_BASE_URL=http://<kompyuter-IP>:8080/api` va Firewall'da 8080 port.
3. **Xavfsizlik:** eski DB paroli va JWT kaliti avval `application.properties`da ochiq yozilgan edi (git indeksidagi baseline'da ham bor). Ular `application-local.properties`ga ko'chirildi, lekin ularni almashtirish tavsiya etiladi; repo'ni ommaga chiqarishdan oldin baseline'ni commit qilmang.
4. ~~Production: HTTPS domen, `PUBLIC_BASE_URL`, release `API_BASE_URL`.~~ — **hozir kerak emas** (loyiha faqat lokal rejimda; kod saqlangan, faollashtirilmagan).

## Lokal muhit (hotspot orqali telefon) — 2026-12-11 tekshiruvi
Rejim: **faqat lokal**. Production deployment boshlanmagan va talab qilinmaydi.

| Tekshiruv | Natija |
|---|---|
| MySQL 8.0.46, `localhost:3306` | ✅ ishlayapti; ma'lumotlar saqlangan: 4 foydalanuvchi, 3 e'lon, 4 rasm (diskda 4 fayl); Flyway v1 baseline + v2 |
| Backend `8080` (VS Code, Java 25, yangi kod) | ✅ `::` (barcha interfeyslar)da tinglaydi; `/api/test` localhost va LAN IP (`10.37.50.3`) orqali javob berdi |
| Rasm URL'lari telefon hostiga moslashadi | ✅ `Host: 192.168.137.1:8080` → `http://192.168.137.1:8080/uploads/...`; rasm 200 `image/jpeg` |
| Android debug cleartext HTTP | ✅ merged manifest va APK'da `usesCleartextTraffic=true` (faqat debug/profile) |
| Telefon uchun APK | ✅ `flutter build apk --debug --dart-define-from-file=config/local/phone-hotspot.json` — APK ichida `http://192.168.137.1:8080` borligi tasdiqlandi |
| Windows Firewall | ⚠️ **Muammo:** VS Code backendi Java 25 (`...pleiades...\java\25\bin\java.exe`) bilan ishlaydi — unga kiruvchi ruxsat yo'q, telefon bloklanadi. Ruxsat faqat JDK 17 (Adoptium) uchun bor. Yechim: `scripts\local\start-backend.ps1` (JDK 17) yoki Administrator sifatida `scripts\local\firewall-allow-8080.ps1` (faqat LocalSubnet). Administrator huquqi bo'lmagani uchun avtomatik qo'llanmadi |
| Mobile Hotspot | ⚠️ tekshiruv vaqtida yoqilmagan; telefon ulanmagan (`flutter devices` — faqat Chrome/Edge). Telefonda haqiqiy sinov foydalanuvchi tomonidan |
| Testlar | ✅ backend 19/19, Flutter 22/22, `flutter analyze` — 0 error/warning (19 info: `material.dart` deprecated) |

Qo'shilgan lokal vositalar:
- `config/local/phone-hotspot.json`, `emulator.json`, `web.json` — `--dart-define-from-file` uchun API manzillari.
- `scripts/local/check-local.ps1` — MySQL, backend, IP, hotspot, Firewall diagnostikasi (faqat o'qiydi).
- `scripts/local/start-backend.ps1` — JDK 17 bilan backend (port band bo'lsa to'xtaydi).
- `scripts/local/run-phone.ps1` — hotspot/Wi‑Fi IP'ni aniqlab `flutter run` yoki `-Apk`.
- `scripts/local/firewall-allow-8080.ps1` — Administrator uchun, TCP 8080 faqat lokal tarmoqqa.
- Ilovada: tarmoq xatosi xabarida server manzili ko'rsatiladi; debug rejimida login ekranida `Server: ...` yozuvi.
- O'zgartirilgan fayllarning zaxirasi: `.local-backups/2026-12-11_lokal-sozlash/` (gitga kirmaydi).

## Eslatmalar
- Real bazadagi sinov foydalanuvchilari: `998000000001` "Audit Test", `998000000002` "E2E Mijoz" (kerak bo'lmasa o'chirish mumkin). Sinov e'lonlari o'chirilgan.
- Ishlatilmayotgan Flutter dependency'lar: `flutter_riverpod`, `go_router`, `google_fonts`, `connectivity_plus` — olib tashlash mumkin (tegilmadi).
- Eski fayllar: `lib/main.dart.backup`, `lib/main.dart.search-backup`, ildizdagi `src/main/java/.../TestController.java` — tegilmadi.
- `lib/features/auth/profile_screen.dart` (eski) o'chirildi — o'rniga `lib/features/profile/profile_screen.dart`; asli git indeksida bor.
