# Makon24 — implementatsiya rejasi

Sana: 2026-12-11. Asos: `docs/MAKON24_TZ.md` va joriy kod auditi.

## 0. Audit xulosasi (koddan tasdiqlangan)

| Soha | Holat |
|---|---|
| Git | Repo yo'q edi. `git init` qilindi, boshlang'ich holat faqat **stage** qilindi (commit yo'q) — `git diff` bilan barcha o'zgarishlarni ko'rish mumkin. |
| DB zaxirasi | `backend/makon24-backend/db-backups/makon24_db_2026-12-11_before_changes.sql` (mysqldump). |
| Backend build | `mvnw test` — BUILD SUCCESS, 1 test (contextLoads, real MySQL talab qiladi). |
| Flutter | `flutter analyze` — 13 ta xabar (1 warning, qolgani info). `test/` bo'sh. |
| Android | `INTERNET` ruxsati faqat debug/profile manifestda; cleartext HTTP sozlanmagan; AVD yo'q (system image `android-37.0` bor). |
| MySQL | `users`, `properties`, `property_images`; FK va indekslar yo'q; sxemani Hibernate `ddl-auto=update` boshqaradi; migratsiya vositasi yo'q. |

### Tasdiqlangan asosiy xatolar
1. **E'lonlar API'si umuman ishlamaydi.** `JacksonConfig` modulsiz `ObjectMapper` (Jackson 2.18) yaratadi; `Property.createdAt` (`LocalDateTime`) serializatsiyasida `InvalidDefinitionException`. Xato `/error`ga yo'naltiriladi, u himoyalangan — mijoz **403** oladi. Jonli backendda tasdiqlandi.
2. **"Boshqa/fallback rasm" muammosining ildizi:** (a) 1-band tufayli e'lonlar umuman kelmaydi; (b) backend rasm URL'ini `app.server.url=http://localhost:8080` bilan yasaydi — Android emulatorda `localhost` emulatorning o'zi, rasm ochilmaydi; (c) Flutter `imageUrl` bo'sh bo'lsa Unsplash'dagi **begona rasmni** ko'rsatadi; (d) `POST /properties` javobida rasm hali yo'q (rasmlar keyin yuklanadi).
3. `GET /api/properties` token talab qiladi; noto'g'ri token ommaviy so'rovni ham 401 bilan bloklaydi.
4. Maxfiy ma'lumotlar (`DB paroli`, `JWT secret`) `application.properties`da.
5. Flutter: mojibake matnlar, sotuv/ijara va kategoriya filtrlari ishlamaydi, sessiya tiklanmaydi, logout yo'q, `baseUrl` qattiq `localhost`.
6. Sevimlilar faqat qurilmada; murojaatlar moduli yo'q; xarita — placeholder.

## Qabul qilingan texnik qarorlar

| Qaror | Sabab |
|---|---|
| Jackson 2 `ObjectMapper` beani olib tashlanadi, javoblar DTO (record) orqali | Spring Boot 4 o'zining Jackson 3'i bilan `java.time`ni to'g'ri seriyalaydi; entity to'g'ridan-to'g'ri chiqmaydi. |
| **Flyway** joriy etiladi (`baseline-on-migrate`, V1 = mavjud sxema, V2 = yangi jadvallar/FK/indekslar); `ddl-auto=validate` | TZ 7-bo'lim. Mavjud ma'lumotlar saqlanadi: bazada V1 o'tkazib yuboriladi, faqat qo'shimchalar qo'llanadi. Destructive amal yo'q. |
| Test uchun H2 (MySQL mode), faqat `test` scope | Testlar real MySQL'ga yozmasin. |
| `spring-boot-starter-validation` | Bean Validation (TZ 7). |
| Maxfiy sozlamalar: env o'zgaruvchilar yoki gitignore qilingan `application-local.properties` | TZ 7, 8. |
| Rasm URL'i so'rov kelgan host asosida absolyut yasaladi (`app.public-base-url` bilan almashtirish mumkin); Flutter nisbiy URL'ni ham o'zi to'ldiradi | Emulator (`10.0.2.2`), telefon (LAN IP) va web (`localhost`) — har biri o'z manzilini oladi. |
| Flutter'da `setState` saqlanadi; session uchun yengil `ChangeNotifier` | TZ 10: katta state-management migratsiyasi yo'q. |
| `API_BASE_URL` — `--dart-define`; default: web → `localhost`, Android → `10.0.2.2` | TZ 8. |
| Xarita: mavjud `flutter_map` + OpenStreetMap (kalitsiz); joylashuv: mavjud `geolocator` | Yangi dependency kerak emas. |
| Rasm ko'rsatish: mavjud `cached_network_image` | Progress va xato placeholder. |
| E'lon o'chirilganda rasmlar (fayl+yozuv), sevimlilar va murojaatlar ham o'chadi | Yetim ma'lumot qolmasin; FK `ON DELETE CASCADE`. |
| Logout — mijoz tomonida tokenni o'chirish | JWT stateless; server sessiyasi yo'q. |

## Bosqichlar

### 1-bosqich — hujjatlar
- [x] `IMPLEMENTATION_PLAN.md`, `IMPLEMENTATION_STATUS.md`
- [ ] `docs/API.md` (yakuniy kontrakt)

### 2-bosqich — backend
1. `pom.xml`: Jackson 2.18 olib tashlash; validation, flyway(+mysql), h2(test), webmvc-test(test).
2. Konfiguratsiya: env/local fayl, CORS sozlanadigan, `/error` ochiq, 401/403 JSON javoblar, JWT filtri noto'g'ri tokenda ommaviy so'rovni bloklamaydi.
3. Global exception handler, `ApiException`, izchil xato formati.
4. Service qatlami: Auth, User, Property (filtr/saralash/sahifalash — JPA Specification), PropertyImage (magic-bytes tekshiruvi, "hammasi yoki hech biri"), Favorite, Inquiry.
5. Flyway V1/V2: `favorites`, `inquiries`, `properties.updated_at`, FK, indekslar.
6. MockMvc integratsion testlar (H2).
7. Real MySQL'da ishga tushirish (8081 port), API smoke test.

### 3-bosqich — Flutter
1. `ApiConfig` (`API_BASE_URL`), `ApiService` (interceptor, xatolarni o'zbekcha `ApiException`ga aylantirish, 401 → sessiya tugaydi).
2. `SessionController`: ilova ochilganda tokenni `/users/me` bilan tekshirish, logout.
3. Modellar: `Property`, `PropertyImage`, `Inquiry`, `AppUser`, `PropertyPage`.
4. Ekranlar: bosh sahifa (sahifalash, kategoriyalar), qidiruv (server filtrlari, saralash, tozalash), tafsilot (galereya, xarita, sevimli, murojaat / egasi uchun boshqaruv), e'lon qo'shish/tahrirlash (rasm qo'shish/o'chirish, koordinata), mening e'lonlarim (holat), sevimlilar (server), murojaatlar (yuborilgan/kelgan, holat yangilash), xarita (markerlar), profil (ism tahriri, logout).
5. Mojibake va statik demo e'lonlarni olib tashlash.
6. Android: `INTERNET` (main), cleartext faqat debug/profile, joylashuv ruxsatlari.
7. Unit/widget testlar.

### 4-bosqich — integratsiya
- Real backend + MySQL bilan end-to-end API ssenariysi (ro'yxatdan o'tish → e'lon → rasm → sevimli → murojaat → holat).
- `flutter analyze`, `flutter test`, `flutter build apk --debug`, `flutter build web`.
- Imkon bo'lsa emulatorda ishga tushirish.

### 5-bosqich — yakunlash
- `README.md`, `docs/API.md`, `.env.example` / `application-local.properties.example`, status hujjati.

## DB migratsiya rejasi
- `V1__baseline_schema.sql` — joriy 3 jadval (yangi bo'sh bazalar uchun). Mavjud bazada Flyway `baseline` qiladi va V1 bajarilmaydi.
- `V2__favorites_inquiries_constraints.sql` — `properties.updated_at`, indekslar, FK (`property_images → properties ON DELETE CASCADE`, `properties.owner_id → users`), `favorites`, `inquiries`.
- Qo'llashdan oldin: yetim yozuvlar 0 ekani tekshirildi; mysqldump zaxirasi olindi.
- `DROP`/`TRUNCATE` yo'q.
