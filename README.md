# Makon24

Koʻchmas mulk eʼlonlari mobil ilovasi: eʼlon joylash, qidirish va filtrlash, rasm galereyasi, xarita, sevimlilar va eʼlon egasiga murojaat yuborish.

> **Hozirgi rejim: faqat lokal ishlab chiqish.** Flutter ilova, Spring Boot backend va MySQL bitta kompyuterda ishlaydi.
> Android telefon kompyuter tarqatayotgan Wi‑Fi hotspot orqali backendga HTTP bilan ulanadi.
> Production server, domen va HTTPS hozir talab qilinmaydi va sozlanmagan (pastdagi 8-boʻlimga qarang).

| Qism | Texnologiya | Papka |
|---|---|---|
| Mobil ilova (Android asosiy, web qoʻshimcha) | Flutter 3.50 / Dart 3.14 | `lib/` |
| Backend REST API | Java 17+, Spring Boot 4.2, Spring Security + JWT | `backend/makon24-backend/` |
| Maʼlumotlar bazasi | MySQL 8 (lokal), Flyway migratsiyalari | `backend/makon24-backend/src/main/resources/db/migration/` |

Hujjatlar: [API](docs/API.md) · [Texnik topshiriq](docs/MAKON24_TZ.md) · [Reja](docs/IMPLEMENTATION_PLAN.md) · [Holat va sinov natijalari](docs/IMPLEMENTATION_STATUS.md)

---

## 1. Tez start (telefon + hotspot)

```
Telefon ──Wi‑Fi hotspot──► Kompyuter 192.168.137.1:8080 (Spring Boot) ──► MySQL localhost:3306
```

1. **MySQL** ishlayotganini tekshiring (Windows xizmati `MySQL80`).
2. **Backend** ishga tushiring (bittasini tanlang):
   - VS Code'da `Makon24BackendApplication` → Run, **yoki**
   - `powershell -ExecutionPolicy Bypass -File scripts\local\start-backend.ps1`
3. **Mobile Hotspot**ni yoqing: Windows Sozlamalar → Tarmoq va Internet → Mobil hotspot → Yoqish. Telefonni shu tarmoqqa ulang.
4. **Tekshiruv:** `powershell -ExecutionPolicy Bypass -File scripts\local\check-local.ps1`
   - Hammasi `[OK]` boʻlishi kerak. Firewall `[XATO]` boʻlsa, 6-boʻlimga qarang.
   - Telefon brauzerida `http://192.168.137.1:8080/api/test` → `{"success":true,...}` chiqishi kerak.
5. **Ilovani telefonda ishga tushiring** (USB debugging yoqilgan telefon ulangan holda):
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\local\run-phone.ps1
   ```
   Skript hotspot IP'ni oʻzi aniqlaydi. USB boʻlmasa, APK yigʻing va telefonga koʻchirib oʻrnating:
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\local\run-phone.ps1 -Apk
   # natija: build\app\outputs\flutter-apk\app-debug.apk
   ```

Debug rejimida login ekranining pastida ilova ulanayotgan server manzili koʻrinadi. Ulanish boʻlmasa, xato xabarida ham shu manzil chiqadi.

## 2. Talablar

- JDK 17+ (`C:\Program Files\Eclipse Adoptium\jdk-17...` yoki VS Code Java)
- MySQL 8 (lokal)
- Flutter 3.50+ va Android SDK; telefonda **Developer options → USB debugging**

## 3. Maʼlumotlar bazasi (bir marta)

```sql
CREATE DATABASE makon24_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'makon24_user'@'localhost' IDENTIFIED BY 'KUCHLI_PAROL';
GRANT ALL PRIVILEGES ON makon24_db.* TO 'makon24_user'@'localhost';
```

Jadvallarni backend ishga tushganda **Flyway** oʻzi yaratadi yoki yangilaydi. Mavjud maʼlumotlar oʻchirilmaydi: eski bazada `baseline` qilinadi, keyin faqat yangi migratsiyalar qoʻshiladi.

## 4. Backend sozlamalari

Maxfiy qiymatlar kodda saqlanmaydi. Ular gitga kirmaydigan lokal faylda turadi:

```powershell
cd backend\makon24-backend
copy application-local.properties.example src\main\resources\application-local.properties
# DB paroli, JWT kaliti va rasmlar papkasini (UPLOAD_DIR) yozing
```

| Sozlama | Lokal qiymat |
|---|---|
| Port | `8080`, barcha tarmoq interfeyslarida (telefon ulana oladi) |
| DB | `jdbc:mysql://localhost:3306/makon24_db` |
| Rasmlar | `app.upload.dir` (absolyut yoʻl), `http://<so'rov kelgan host>:8080/uploads/...` orqali beriladi |
| Rasm URL hosti | Soʻrov kelgan manzil: telefonga `192.168.137.1`, emulatorga `10.0.2.2`, webga `localhost` |
| CORS (faqat web uchun) | `http://localhost:*`, `http://127.0.0.1:*`. Mobil ilovaga CORS kerak emas |

Buyruqlar:

```powershell
cd backend\makon24-backend
.\mvnw.cmd spring-boot:run      # JAVA_HOME = JDK 17+
.\mvnw.cmd test                 # 19 ta test (H2 xotira bazasida, lokal MySQL'ga tegmaydi)
```

## 5. Flutter: API_BASE_URL

Manzil `--dart-define` yoki `config/local/*.json` fayli orqali beriladi:

| Qayerda | Buyruq | API_BASE_URL |
|---|---|---|
| Telefon (Windows hotspot) | `flutter run --dart-define-from-file=config/local/phone-hotspot.json` | `http://192.168.137.1:8080/api` |
| Telefon (boshqa IP) | `flutter run --dart-define=API_BASE_URL=http://<IP>:8080/api` | `ipconfig` dagi IPv4 |
| Android emulator | `flutter run` (standart) | `http://10.0.2.2:8080/api` |
| Web (Chrome) | `flutter run -d chrome` (standart) | `http://localhost:8080/api` |

```powershell
flutter pub get
flutter analyze
flutter test                                  # 22 ta test
flutter build apk --debug --dart-define-from-file=config/local/phone-hotspot.json
flutter build web
```

**Lokal HTTP:** shifrlanmagan HTTP ruxsati (`usesCleartextTraffic`) faqat **debug** va **profile** build'larda yoqilgan (`android/app/src/debug|profile/AndroidManifest.xml`). Shuning uchun telefonda doim **debug** build ishlating (`flutter run` yoki `flutter build apk --debug`). Release APK lokal HTTP backendga ulanmaydi — bu atayin shunday qilingan.

## 6. Windows Firewall (telefon ulanmasa)

Telefon kompyuterga 8080 port orqali kiradi. Windows bunga dastur yoki port boʻyicha ruxsat berishi kerak:

- `scripts\local\start-backend.ps1` backendni **JDK 17 (Adoptium)** bilan ishga tushiradi. Bu Java uchun Firewall ruxsati allaqachon mavjud.
- **VS Code** backendni oʻzining **Java 25** si bilan ishga tushiradi. Unga ruxsat yoʻq, shuning uchun telefon bloklanadi. Yechim — bir marta **Administrator** PowerShell'da:
  ```powershell
  powershell -ExecutionPolicy Bypass -File scripts\local\firewall-allow-8080.ps1
  ```
  Bu buyruq TCP 8080 portni **faqat lokal tarmoq** uchun ochadi (internetdan kirish ochilmaydi). Qoidani olib tashlash: `Remove-NetFirewallRule -DisplayName 'Makon24 backend 8080 (lokal)'`

## 7. Muammolarni aniqlash

| Belgi | Sabab va yechim |
|---|---|
| Ilovada “Server bilan bogʻlanib boʻlmadi (http://…)” | Koʻrsatilgan IP notoʻgʻri, hotspot oʻchiq, backend ishlamayapti yoki Firewall bloklagan. `check-local.ps1` ni ishga tushiring |
| Telefon brauzerida `/api/test` ochilmaydi | Firewall (6-boʻlim) yoki telefon hotspotga emas, mobil internetga ulangan |
| Rasmlar chiqmaydi | Backend `app.upload.dir` papkasini topa olmayapti; `application-local.properties` dagi yoʻlni tekshiring |
| `8080 port band` | Backend allaqachon ishlayapti (masalan, VS Code'da). Ikkinchisini ishga tushirmang |
| Hotspot IP `192.168.137.1` emas | `run-phone.ps1 -Ip <IP>` yoki `config/local/phone-hotspot.json` ni oʻzgartiring |

## 8. Production (hozir ishlatilmaydi)

Kod productionga tayyor imkoniyatlarni saqlaydi, lekin ular **faollashtirilmagan**:
- `PUBLIC_BASE_URL` boʻsh — rasm URL'lari soʻrov kelgan hostdan olinadi;
- release build'da cleartext HTTP oʻchiq.

Server, domen va HTTPS kerak boʻlgandagina `--dart-define=API_BASE_URL=https://...` va `PUBLIC_BASE_URL` sozlanadi. Hozir buning keragi yoʻq.

## 9. Arxitektura qisqacha

```
lib/
  core/        api_config (API_BASE_URL), app_theme, formatters (oʻzbekcha yorliqlar)
  models/      Property, PropertyFilter, Inquiry, AppUser
  services/    api_service (Dio, token, xatolar), app_state (sessiya, sevimlilar, murojaatlar), property_pager
  widgets/     rasm/placeholder, loading/empty/error, eʼlon kartasi
  features/    auth, home, search, properties, favorites, inquiries, map (OpenStreetMap), profile
config/local/  telefon / emulator / web uchun API_BASE_URL fayllari
scripts/local/ check-local, start-backend, run-phone, firewall-allow-8080
backend/makon24-backend/  controller → service → repository → entity / dto; common, security (JWT)
```
