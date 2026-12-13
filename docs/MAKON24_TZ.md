# MAKON24 — MOBIL ILOVA TEXNIK TOPSHIRIG‘I

**Hujjat turi:** Texnik topshiriq (TZ) va Claude Code uchun implementatsiya yo‘riqnomasi  
**Loyiha:** Makon24  
**Asosiy platforma:** Android (Flutter)  
**Qo‘shimcha platforma:** mavjud web versiyasini saqlash va buzmaslik  
**Backend:** Java + Spring Boot  
**Ma’lumotlar bazasi:** MySQL  
**Interfeys tili:** o‘zbek tili (lotin yozuvi)  
**Hujjat holati:** mavjud loyiha kodini tekshirish asosida amalga oshiriladigan TZ

---

## 1. Loyiha haqida

Makon24 — ko‘chmas mulk obyektlarini e’lon qilish, qidirish, ko‘rish, saqlash va mijozlar murojaatlarini boshqarish uchun mo‘ljallangan mobil ilova. Ilova uy, kvartira, hovli, yer uchastkasi va boshqa ko‘chmas mulk obyektlarini sotish yoki ijaraga berish e’lonlarini yagona tizimda boshqarishi kerak.

Asosiy maqsad — foydalanuvchi ilovada ro‘yxatdan o‘tishi, tizimga kirishi, e’lonlarni qidirishi, batafsil ko‘rishi, sevimlilarga qo‘shishi, o‘z e’lonini joylashtirishi va e’lon egasiga murojaat yuborishi mumkin bo‘lgan ishlaydigan mahsulot yaratish.

Ilova faqat maket yoki demo bo‘lmasligi kerak. E’lonlar, foydalanuvchilar, rasmlar va murojaatlar backend hamda MySQL orqali saqlanishi va olinishi shart. Ishlab chiqarish interfeysida statik demo e’lonlardan foydalanilmasin.

## 2. Mavjud loyiha bo‘yicha boshlang‘ich ma’lumot

Quyidagi ma’lumotlar avvalgi ishlab chiqish bosqichlarida qayd etilgan. Claude Code ishni boshlashdan oldin ularning barchasini joriy koddan qayta tekshirishi shart; eskirgan yoki o‘zgargan bo‘lishi mumkin.

- Loyihaning Windows yo‘li: `C:\Users\diydorbek\Desktop\uytop`.
- Ilovaning ko‘rinadigan nomi: `Makon24`; boshlang‘ich papka va Flutter package nomi `uytop` bo‘lishi mumkin.
- Frontend: Flutter; Android asosiy platforma, web platformasi avval qo‘shilgan.
- Backend: `backend\makon24-backend` ichidagi Spring Boot Maven loyihasi.
- Backend Java package: `uz.makon24.makon24_backend`.
- Ma’lumotlar bazasi: MySQL, avval `makon24_db` nomi ishlatilgan.
- Frontendda Dio va flutter_secure_storage ishlatilgan/qo‘shilgan bo‘lishi mumkin.
- Backendda JWT asosidagi autentifikatsiya va Spring Security mavjud.
- Avval ishlatilgan API manzili: `http://localhost:8080/api`; mobil emulator, haqiqiy telefon va web uchun alohida konfiguratsiya kerak.
- Oldin mavjud bo‘lgan endpointlar: `POST /api/auth/register`, `POST /api/auth/login`, `GET/POST /api/properties`, `GET /api/properties/my`, `PUT/DELETE /api/properties/{id}` va `GET /api/test`. Joriy endpointlar koddan tasdiqlansin.
- E’lon modelida `title`, `description`, `price`, `propertyType`, `category`, `address`, `city`, `rooms`, `area`, `lat`, `long` kabi maydonlar ishlatilgan bo‘lishi mumkin.
- Frontendda bosh sahifa, qidiruv, sevimlilar, xarita, profil, e’lon qo‘shish va mening e’lonlarim oqimlari boshlangan.
- E’lon rasmi yuklangandan keyin kartada noto‘g‘ri yoki fallback rasm ko‘rinishi muammosi kuzatilgan. Bu holat alohida tekshirilsin va tuzatilsin.

## 3. Maqsad va ish doirasi

### 3.1 Asosiy foydalanuvchi ssenariylari

1. Foydalanuvchi ro‘yxatdan o‘tadi va tizimga kiradi.
2. Bosh sahifada faol e’lonlarni ko‘radi.
3. Qidiruv orqali shahar, narx, tur, xona soni va boshqa mezonlar bo‘yicha e’lon topadi.
4. E’lon tafsilotlari, rasmlari va joylashuvini ko‘radi.
5. E’lonni sevimlilarga qo‘shadi yoki olib tashlaydi.
6. Yangi e’lon joylashtiradi, rasmlar yuklaydi, keyinchalik tahrirlaydi yoki o‘chiradi.
7. O‘z e’lonlari ro‘yxatini va ularning holatini ko‘radi.
8. E’lon egasiga murojaat yuboradi.
9. E’lon egasi kelgan murojaatlarni ko‘radi va holatini yangilaydi.
10. Profil ma’lumotlari va sessiyasini boshqaradi.
11. Xarita orqali joylashuvdagi e’lonlarni ko‘radi.

### 3.2 Ushbu bosqich doirasiga kirmaydigan ishlar

- To‘lov tizimi, escrow, kredit/ipoteka hisob-kitobi yoki elektron shartnoma — alohida talab bo‘lmasa, qo‘shilmasin.
- Alohida administrator web-paneli — hozirgi kodda mavjud bo‘lmasa va alohida talab berilmasa, ushbu mobil ilova doirasiga majburan kiritilmasin.
- Pullik SMS, push-xabarnoma provayderi yoki tashqi geokodlash API kalitlari — mavjud sozlamalar bo‘lmasa, soxta integratsiya yaratilmasin. Avval bepul/local yechim yoki konfiguratsiya nuqtasi tayyorlansin.

## 4. Platforma va texnologiyalar

| Qism | Talab |
|---|---|
| Mobil frontend | Flutter, Android birinchi darajali platforma |
| Qo‘shimcha frontend | Hozirgi web target bo‘lsa, build ishlashini saqlash |
| Backend | Mavjud Spring Boot/Java loyihasini davom ettirish |
| Ma’lumotlar bazasi | MySQL |
| API | REST, JSON; rasm yuborish uchun multipart/form-data |
| Autentifikatsiya | Mavjud JWT mexanizmini tekshirib, xavfsiz davom ettirish |
| HTTP mijoz | Mavjud Dio konfiguratsiyasini afzal ko‘rish |
| Token saqlash | Androidda xavfsiz storage; web uchun mos va xavfsiz yechimni alohida tekshirish |
| Rasmlar | Serverdagi yoki mavjud saqlash servisidagi haqiqiy fayllar; URL backenddan qaytishi kerak |
| Xarita | Mavjud kutubxonani saqlash; bo‘lmasa API kalitisiz OpenStreetMap asosidagi yechimni baholash |

Yangi kutubxona faqat zarur bo‘lsa qo‘shilsin. Avval `pubspec.yaml`, `pom.xml` va mavjud arxitektura tekshirilsin. Keraksiz katta refaktor qilinmasin.

## 5. Interfeys va dizayn talablari

- Zamonaviy, sodda, ishonchli ko‘chmas mulk platformasi ko‘rinishi.
- Asosiy fon: oq yoki juda och kulrang (`#F7F8F6`).
- Asosiy rang: yashil (`#176B55`) — mavjud dizayn bilan mos bo‘lsa saqlansin.
- Tugmalar va muhim harakatlar aniq, ko‘rinadigan bo‘lsin.
- Material 3 tamoyillaridan foydalanish; mavjud dizayn tizimi bo‘lsa, uni izchil davom ettirish.
- Barcha foydalanuvchiga ko‘rinadigan matnlar o‘zbek tilida, lotin yozuvida va imlo jihatdan to‘g‘ri bo‘lsin.
- Kichik ekranlarda ham elementlar kesilmasin; klaviatura forma maydonlarini yopib qo‘ymasligi kerak.
- Har bir ekranda loading, empty, error va retry holatlari bo‘lsin.
- Rasmlar yuklanayotganda progress; rasm topilmasa aniq placeholder; noto‘g‘ri URL tufayli ilova qulamasligi kerak.
- Bir xil komponentlar uchun yagona rang, radius, spacing, shrift va ikonka uslubi ishlatilsin.

## 6. Funksional talablar

### 6.1 Ro‘yxatdan o‘tish, kirish va sessiya

- Ro‘yxatdan o‘tish formasi: backendning mavjud kontraktiga mos maydonlar (masalan, ism, telefon/email, parol).
- Kirish va chiqish (logout).
- Telefon/email va parol uchun frontend hamda backend validatsiyasi.
- Xatolar foydalanuvchiga tushunarli o‘zbek tilida ko‘rsatilsin.
- JWT token xavfsiz saqlansin; ilova qayta ochilganda sessiya holati tekshirilsin.
- Token muddati tugasa, 401 javoblar to‘g‘ri boshqarilsin; cheksiz login loop bo‘lmasin.
- Himoyalangan sahifalarga login qilmagan foydalanuvchi kira olmasin.
- Mavjud role modeli (masalan, `CLIENT`) buzilmasin; yangi rollar faqat zarurat isbotlansa qo‘shilsin.

### 6.2 Bosh sahifa va e’lonlar lentasi

- Backenddan faol e’lonlar ro‘yxatini olish.
- E’lon kartasida kamida asosiy rasm, sarlavha, narx, shahar/manzil, e’lon turi va muhim xususiyatlar ko‘rsatilsin.
- Sahifalash yoki “yana yuklash” mexanizmi ko‘p e’lonlarda ishlashi kerak.
- Yangi e’lon qo‘shilgandan so‘ng ro‘yxat backenddan yangilansin.
- Statik demo e’lonlar ishlab chiqarish lentasida ko‘rsatilmasin.

### 6.3 Qidiruv va filtrlar

- Matn bo‘yicha qidiruv: sarlavha, shahar, manzil.
- E’lon yo‘nalishi: sotuv/ijara — mavjud modelga moslashtirilsin.
- Ko‘chmas mulk turi/kategoriya: kvartira, hovli/uy, yer va mavjud kategoriyalar.
- Shahar tanlash.
- Narxning minimal va maksimal qiymati.
- Xonalar soni va maydon bo‘yicha filtrlar (ma’lumot mavjud bo‘lsa).
- Saralash: yangi e’lonlar, narx o‘sish/kamayish tartibi.
- Filtrlarni tozalash va tanlangan filtrlarni ko‘rinadigan saqlash.
- Filtrlar backendda qo‘llab-quvvatlanmasa, API kontrakti xavfsiz kengaytirilsin; barcha e’lonlarni telefonga yuklab, katta ro‘yxatni faqat frontendda filtrlashga tayanilmasin.

### 6.4 E’lon tafsilotlari

- To‘liq rasm galereyasi va asosiy rasm.
- Sarlavha, narx, tavsif, tur/kategoriya, shahar/manzil, xona, maydon va boshqa mavjud maydonlar.
- Xarita/joylashuv (koordinata bo‘lsa).
- E’lon egasi haqidagi xavfsiz, ommaga ko‘rsatishga ruxsat etilgan ma’lumot.
- Sevimliga qo‘shish/o‘chirish.
- “Murojaat yuborish” harakati.
- E’lon egasi o‘z e’lonini ko‘rayotgan bo‘lsa, murojaat tugmasi o‘rniga tahrirlash/boshqarish amallari ko‘rsatilishi mumkin.

### 6.5 E’lon yaratish va rasmlar yuklash

- Forma: sarlavha, tavsif, narx, sotuv/ijara, mulk turi/kategoriya, shahar, manzil, xona, maydon, joylashuv koordinatalari va rasmlar.
- Majburiy maydonlar aniq belgilanadi; narx va maydon musbat bo‘lishi tekshiriladi.
- Bir yoki bir nechta rasm tanlash (mavjud `image_picker` integratsiyasini tekshirish).
- Rasmlar backendga multipart orqali yuborilsin; saqlangan rasm URL(lar)i API javobida qaytsin.
- Rasm URL'i web va Androidda to‘g‘ri ochilishi, localhost noto‘g‘ri ishlatilmasligi tekshirilsin.
- Rasm yuklash xatosi butun e’lonni jim turib muvaffaqiyatli deb ko‘rsatmasin.
- Tahrirlashda eski rasmlarni saqlash, yangi rasm qo‘shish va (backend qo‘llasa) o‘chirish imkoniyati.
- Mavjud rasm ko‘rsatishdagi “boshqa/fallback rasm chiqishi” muammosi ildizigacha tekshirilsin: API javobi, saqlash nomi, URL, static resource mapping, JSON mapping va Flutter `imageUrl` bog‘lanishi.

### 6.6 Mening e’lonlarim

- Faqat joriy foydalanuvchining e’lonlari ko‘rsatilsin.
- E’lonni ko‘rish, tahrirlash va o‘chirish.
- O‘chirishdan oldin tasdiqlash oynasi.
- Loading, empty va error holatlari.
- Mulk egasi tekshiruvi backendda majburiy; boshqa foydalanuvchi e’lonini o‘zgartirish yoki o‘chirish mumkin bo‘lmasin.

### 6.7 Sevimlilar

- Sevimliga qo‘shish/o‘chirish.
- Ilova qayta ochilganda holat saqlanishi.
- Foydalanuvchi akkauntiga bog‘langan server saqlovi afzal. Agar mavjud API bo‘lmasa, backendda favorites jadvali va endpointlarini joriy arxitekturaga mos qo‘shish.
- Faqat lokal xotirada saqlash yakuniy yechim bo‘lmasin, agar akkauntlararo sinxronlash talab qilinsa.

### 6.8 Mijoz murojaatlari

- Mijoz e’lon bo‘yicha murojaat yubora olsin. Murojaatda e’lon ID, yuboruvchi, e’lon egasi, xabar va vaqt saqlansin.
- Mijoz o‘zi yuborgan murojaatlar ro‘yxatini ko‘rsin.
- E’lon egasi o‘z e’lonlariga kelgan murojaatlarni ko‘rsin.
- Murojaat holatlari: yangi, ko‘rib chiqilmoqda, javob berildi/yakunlandi (mavjud tizimga mos status nomlari bilan).
- Foydalanuvchi faqat o‘ziga tegishli murojaatlarni ko‘rsin; huquqlar backendda tekshirilsin.
- Mavjud backendda bu modul bo‘lmasa, entity, repository, service, controller, DTO, validatsiya va DB migratsiyasi qo‘shilsin.

### 6.9 Xarita

- Koordinatasi bor e’lonlar xaritada marker sifatida chiqsin.
- Marker tanlanganda e’lonning qisqa kartasi va tafsilotiga o‘tish imkoniyati bo‘lsin.
- Joylashuv ruxsati rad etilsa ham xarita va e’lonlar ishlashda davom etsin.
- Yangi e’lon kiritishda koordinata tanlash mavjud kutubxona imkoniyati bilan bajarilsin; mavjud bo‘lmasa, avval oddiy manzil/koordinata kiritish va keyin xaritada belgilash yechimi tanlansin.
- Tashqi servis kaliti talab qiladigan xarita tanlansa, kalit bo‘lmaganda ilova qulamasligi va sozlash hujjatlashtirilishi shart.

### 6.10 Profil

- Joriy foydalanuvchi ma’lumotlarini ko‘rsatish.
- Mening e’lonlarim, mening murojaatlarim/kelgan murojaatlar (kerakli navigatsiya) va chiqish amallari.
- Profilni tahrirlash faqat backend endpointi mavjud yoki xavfsiz qo‘shilgan bo‘lsa yoqilsin.
- Logout tokenni tozalashi va login ekraniga olib borishi kerak.

## 7. Backend va API talablari

- Mavjud Spring Boot arxitekturasini saqlash: Controller → Service → Repository → Entity/DTO qatlamlari.
- API javoblari izchil formatda bo‘lsin; xatolar uchun global exception handling qo‘llansin.
- Bean Validation orqali kiruvchi ma’lumotlar tekshirilsin.
- JWT filter va Spring Security ruxsatlari endpointlar bo‘yicha aniq bo‘lsin.
- Parollar BCrypt yoki amaldagi xavfsiz password encoder bilan xeshlansin.
- `GET /api/properties` ommaviy faol e’lonlarni qaytarsin; `/my` faqat autentifikatsiyalangan foydalanuvchini qaytarsin.
- E’lon yaratish/tahrirlash/o‘chirishda foydalanuvchi egasi server tomonida tekshirilsin.
- Favorites va inquiries endpointlari aniq huquq nazoratiga ega bo‘lsin.
- CORS faqat kerakli development/production originlarga ruxsat bersin; productionda `*` bilan xavfli ochib qo‘yilmasin.
- Fayl yuklashda MIME turi, kengaytma, hajm limiti va fayl nomi tekshirilsin; foydalanuvchi yuborgan fayl nomiga to‘liq ishonilmasin.
- Maxfiy ma’lumotlar (DB paroli, JWT secret, API key) kodga qattiq yozilmasin; environment variable yoki mahalliy konfiguratsiya ishlatilsin.
- DB sxemasi uchun mavjud migratsiya vositasi bo‘lsa, uni davom ettirish; bo‘lmasa Flyway kabi migratsiyani ehtiyotkorlik bilan joriy etishni baholash. Mavjud ma’lumotlarni o‘chiradigan `DROP`, `TRUNCATE` yoki destructive migration tasdiqsiz bajarilmasin.

### 7.1 API kontrakti

Claude Code avval mavjud endpointlarni inventarizatsiya qilib, `docs/API.md` fayliga yozsin. Quyidagi funksional guruhlar to‘liq ta’minlansin (endpoint nomlari mavjud uslubga mos tanlansin):

- Auth: register, login, current user, logout (agar server-side sessiya ishlatilsa).
- Properties: list, detail, create, update, delete, my listings, filter/search.
- Property images: upload/list/delete yoki e’lon API ichidagi mos multipart oqimi.
- Favorites: list, add, remove yoki toggle.
- Inquiries: create, sent by me, received by me, detail, status update.

API yo‘llari va JSON maydonlari taxmin bilan yozilmasin — kodda yagona kontrakt yaratilishi va Flutter bilan moslashtirilishi kerak.

## 8. Android, web va tarmoq sozlamalari

- `localhost` Android emulator ichida kompyuterning o‘zini anglatmaydi. Android emulator uchun development API manzili odatda `http://10.0.2.2:8080/api` bo‘ladi.
- Web brauzerda backend kompyuterning o‘zida ishlasa `http://localhost:8080/api` ishlatilishi mumkin.
- Haqiqiy telefonda kompyuterning lokal tarmoq IP manzili va bir xil Wi‑Fi/tarmoq talab qilinishi mumkin.
- Bitta hard-coded URL o‘rniga `--dart-define=API_BASE_URL=...` yoki loyiha uslubiga mos environment konfiguratsiyasi ishlatilsin.
- Development HTTP va production HTTPS alohida boshqarilsin. Cleartext trafik ruxsati faqat development zarur bo‘lsa yoqilsin.
- Android manifestdagi INTERNET permission va kerakli platforma ruxsatlari tekshirilsin.
- Release buildda debug sozlamalari, test tokenlar yoki maxfiy kalitlar qolmasin.

## 9. Xavfsizlik, maxfiylik va ishonchlilik

- Har bir e’lon, sevimli va murojaat uchun server-side ownership/authorization tekshiruvi.
- Parollar, JWT va maxfiy kalitlar logga chiqarilmasin.
- API xatolari foydalanuvchiga texnik stack trace ko‘rsatmasin.
- Foydalanuvchi kiritgan matnlar validatsiya qilinsin; SQL so‘rovlar parametrli/JPA orqali bajarilsin.
- Tarmoq uzilishi, timeout, 401, 403, 404 va 500 holatlari alohida, tushunarli boshqarilsin.
- Ilova bekorga qulamasin; null, bo‘sh rasm ro‘yxati va yaroqsiz koordinatalar xavfsiz boshqarilsin.
- Loglar development uchun foydali, production uchun maxfiy ma’lumotlarsiz bo‘lsin.

## 10. Arxitektura va kod sifati

- Avval mavjud arxitekturani o‘rgan; ishlayotgan qismlarni sabab bo‘lmasdan qayta yozma.
- Flutterda UI, model, API service va state boshqaruvini izchil ajrat.
- Hozirgi loyiha `setState` ishlatsa, butun loyihani katta state management kutubxonasiga sababsiz ko‘chirma.
- Takrorlanuvchi UI elementlarini qayta ishlatiladigan widgetlarga ajrat.
- API chaqiruvlari widget ichida tarqoq bo‘lib ketmasin; mavjud `ApiService`ni tizimli davom ettir.
- Backendda biznes mantiqi controller ichida to‘planmasin; service qatlamida bo‘lsin.
- Nomi tushunarli, null safetyga mos, keraksiz murakkabliksiz kod yoz.
- Keraksiz dependency qo‘shma; qo‘shilgan har bir dependency sababi hujjatlashtirilsin.

## 11. Sinov va qabul mezonlari

Loyiha quyidagi mezonlar bajarilgandagina yakunlangan deb hisoblansin:

1. Android ilova muvaffaqiyatli build bo‘ladi va ishga tushadi.
2. Ro‘yxatdan o‘tish, login va logout real backend bilan ishlaydi.
3. E’lonlar MySQL/backenddan olinadi; statik demo e’lonlar asosiy oqimda yo‘q.
4. Qidiruv va filtrlar real natija beradi.
5. E’lon tafsilotlari to‘liq ochiladi.
6. E’lon yaratish, rasm yuklash, tahrirlash va o‘chirish ishlaydi.
7. Yuklangan e’lonning aynan o‘z rasmi kartada va tafsilotda chiqadi.
8. Foydalanuvchi faqat o‘z e’lonini tahrirlay/ochira oladi.
9. Sevimlilar qayta kirganda saqlanadi.
10. Mijoz murojaat yubora oladi; e’lon egasi uni ko‘radi va holatini boshqaradi.
11. Xarita koordinatasi bor e’lonlarni ko‘rsatadi; ruxsat rad etilsa ham ilova ishlaydi.
12. Profil va navigatsiya ishlaydi; logout sessiyani tozalaydi.
13. Loading, empty, error va retry holatlari muhim ekranlarda mavjud.
14. Backend build/test va Flutter analyze/test natijalari tekshirilgan; yangi xatolar qolmagan.
15. Web target avval mavjud bo‘lsa, imkon qadar buildi buzilmagan va API base URL to‘g‘ri sozlangan.
16. README, API hujjati, ishga tushirish yo‘riqnomasi va konfiguratsiya namunalari yangilangan.

## 12. Amalga oshirish rejasi

Claude Code quyidagi tartibda ishlasin. Har bosqich yakunida o‘zgarishlar va tekshiruv natijalarini qayd etsin.

### 0-bosqich — xavfsiz audit

- `git status` va loyiha tuzilmasini tekshir.
- Flutter `pubspec.yaml`, Android konfiguratsiya, backend `pom.xml`, `application*.yml/properties`, entity, repository, controller, security va DB konfiguratsiyalarini ko‘r.
- Mavjud ekranlar, API kontraktlari, rasm saqlash va xarita yechimini inventarizatsiya qil.
- Mavjud test/build holatini o‘lcha; eski xatolarni yangilaridan ajrat.
- Fayllarni o‘chirma, DBni tozalama, mavjud ishlaydigan funksiyalarni buzma.

### 1-bosqich — reja va tayanch holat

- `docs/IMPLEMENTATION_PLAN.md` yarat.
- `docs/IMPLEMENTATION_STATUS.md` yarat va bajarilgan ishlarni yangilab bor.
- API kontraktini `docs/API.md`da hujjatlashtir.
- Zarur DB o‘zgarishlari uchun migratsiya rejasini yoz.
- Auditdan keyin foydalanuvchidan har bir mayda qadam uchun ruxsat so‘rab to‘xtab qolma; xavfsiz, qaytarish mumkin bo‘lgan ishlarni davom ettir. Ma’lumot yo‘qotishi yoki tashqi xizmatga xarajat keltirishi mumkin bo‘lgan ish oldidan albatta so‘ra.

### 2-bosqich — backendni to‘liq yakunlash

- Auth, properties, image upload, favorites va inquiries oqimlarini tekshir va yetishmayotgan qismlarini yarat.
- DTO, validation, authorization, exception handling va migratsiyalarni qo‘sh.
- API endpointlarni test qil.
- Rasm URL va fayl saqlash muammosini ildizidan tuzat.

### 3-bosqich — Flutter ilovasini yakunlash

- Auth va sessiya boshqaruvi.
- Bosh sahifa, e’lon lentasi, qidiruv va filtrlar.
- E’lon tafsilotlari va galereya.
- E’lon yaratish/tahrirlash/o‘chirish va “Mening e’lonlarim”.
- Sevimlilar.
- Murojaatlar: yuborilgan va kelib tushgan.
- Xarita va profil.
- Barcha ekranlarda loading/empty/error holatlari va responsive UI.

### 4-bosqich — integratsiya va sinov

- Emulator, web (mavjud bo‘lsa) va API URL konfiguratsiyalarini tekshir.
- Haqiqiy backend bilan ro‘yxatdan o‘tishdan e’lon/murojaatgacha end-to-end ssenariylarni bajar.
- Flutter `flutter analyze` va mavjud testlarni ishga tushir.
- Backend Maven test/buildni ishga tushir.
- Aniqlangan yangi xatolarni tuzatib, testlarni takrorla.

### 5-bosqich — yakunlash

- README'da backend va Flutter'ni ishga tushirish buyruqlarini yoz.
- `.env.example` yoki config namunasini secretsiz yarat.
- `docs/API.md`, `docs/IMPLEMENTATION_STATUS.md` va sinov natijalarini yangila.
- Android debug/release build bo‘yicha bajarilgan holatni qayd et.
- Yakuniy hisobotda bajarilgan, bajarilmagan, tashqi kalit talab qiladigan va foydalanuvchi bajarishi kerak bo‘lgan ishlarni aniq ajrat.

## 13. Claude Code uchun majburiy ish qoidalari

- Eng avval loyiha ichidagi ko‘rsatmalarni (`CLAUDE.md`, README va docs) o‘qi.
- Mavjud kodni tekshirmasdan yangi arxitektura to‘qima.
- “Tahlil qilib berdim” bilan ishni tugatma: auditdan so‘ng implementatsiyani boshlagin.
- Katta vazifani kichik, tekshiriladigan bosqichlarga bo‘l; har bosqichda build/test qil.
- Bir vaqtning o‘zida ko‘p faylni sababsiz almashtirma; kichik va tushunarli diff qil.
- Foydalanuvchining oldingi o‘zgarishlarini saqla; `git status`dagi mavjud o‘zgarishlarni bekor qilma.
- `git reset --hard`, `git clean -fd`, `DROP DATABASE`, `TRUNCATE`, ommaviy delete yoki boshqa xavfli/destruktiv buyruqlarni aniq ruxsatsiz bajarма.
- Parol, JWT secret, API key yoki boshqa maxfiy ma’lumotni so‘rama va repoga yozma. Zarur bo‘lsa placeholder bilan config misoli yarat.
- Buildni tekshirmasdan “tayyor” deb aytma. Har bir tugallangan modul uchun o‘tkazilgan testni ko‘rsat.
- Biror tashqi kalit/akkaunt yoki haqiqiy qurilma talab qilinsa, qolgan mustaqil ishlarni davom ettir va faqat bloklangan qismini qayd et.
- Javoblarni o‘zbek tilida, qisqa va aniq ber; texnik identifikatorlarni o‘zgartirma.

## 14. Yakuniy topshiriladigan natijalar

- Ishlaydigan Flutter Android ilovasi.
- Mavjud web qo‘llab-quvvatlashi saqlangan (agar loyiha boshida mavjud bo‘lsa).
- Ishlaydigan Spring Boot REST backend.
- MySQL sxemasi va xavfsiz migratsiyalar.
- JWT asosidagi autentifikatsiya va ruxsat tekshiruvlari.
- E’lonlar, qidiruv, rasmlar, sevimlilar, xarita, profil va murojaatlar modullari.
- Flutter va backend test/build natijalari.
- `README.md`, `docs/API.md`, `docs/IMPLEMENTATION_PLAN.md`, `docs/IMPLEMENTATION_STATUS.md`.

---

## 15. Claude Code'ga yuboriladigan asosiy prompt

Quyidagi promptni Claude Code terminalida loyiha ildiz papkasida yuboring. TZ fayli loyiha ichidagi `docs/MAKON24_TZ.md` yo‘lida bo‘lishi kerak.

```text
Sen Makon24 loyihasining senior Flutter, Java Spring Boot va MySQL muhandisi sifatida ishlaysan. Maqsading — ushbu mavjud loyihani to‘liq ishlaydigan, testdan o‘tgan Android mobil ilovaga aylantirish. Mavjud web target bo‘lsa, uni buzmasdan saqla.

1. Avval docs/MAKON24_TZ.md faylini boshidan oxirigacha o‘qi. Keyin CLAUDE.md, README va mavjud docs fayllarini o‘qi.
2. Loyiha tuzilmasini, Flutter kodini, Android sozlamalarini, Spring Boot backendni, MySQL entity/migratsiyalarini, JWT securityni, API endpointlarni va rasm yuklash oqimini tekshir.
3. Hech narsani taxmin qilma: mavjud koddan tasdiqla. Avvalgi foydalanuvchi o‘zgarishlarini saqla. Git statusni tekshir; mavjud o‘zgarishlarni bekor qilma.
4. Dastlab qisqa audit va bosqichma-bosqich reja tuz, docs/IMPLEMENTATION_PLAN.md hamda docs/IMPLEMENTATION_STATUS.md yarat.
5. Faqat audit bilan to‘xtama. Reja asosida ishni amalda bajar: backend API, DB, Flutter UI, integratsiya, test va hujjatlar. TZdagi qabul mezonlari bajarilguncha bosqichma-bosqich davom et.
6. Avvalgi statik demo e’lonlarni asosiy ilova oqimidan olib tashla; barcha e’lonlar backenddan kelishi kerak. E’lon rasmi yuklangandan keyin aynan o‘sha rasm kartada va tafsilotda chiqishini tekshir va tuzat.
7. Murojaatlar modulini to‘liq ishlat: mijoz murojaat yuborsin, e’lon egasi qabul qilingan murojaatlarni ko‘rsin va holatini yangilasin. Favorites serverda foydalanuvchi akkauntiga bog‘langan bo‘lsin.
8. Android emulator, web va haqiqiy telefon uchun API_BASE_URL konfiguratsiyasini ajrat. Android emulatorda localhost muammosini hisobga ol. Maxfiy kalitlarni kodga yozma.
9. Har bir bosqichdan keyin tegishli Flutter analyze/test va Maven test/build buyruqlarini bajar. Xatolarni tuzat va qayta tekshir. Tekshirilmagan funksiyani tayyor deb e’lon qilma.
10. Mavjud ishlayotgan arxitekturani sababsiz qayta yozma; keraksiz dependency qo‘shma. DB ma’lumotlarini o‘chiradigan yoki boshqa xavfli amallarni aniq ruxsatsiz bajarма.
11. Tashqi API key yoki foydalanuvchi harakati talab qilinsa, o‘sha qismni hujjatlashtir, ammo boshqa mustaqil ishlarni davom ettir.
12. Barcha izohlar, hisobotlar va foydalanuvchi interfeysi o‘zbek tilida bo‘lsin. Kod nomlari texnik standartlarga mos qolsin.

Boshlash: TZni o‘qi, repository auditini bajar, mavjud build holatini qayd et, reja tuz va implementatsiyani boshlagin. Faqat maslahat berib to‘xtab qolma.
```

## 16. Ishlatish tartibi

1. Ushbu hujjatdagi `MAKON24_TZ.md` faylini loyiha ildizida `docs` papkasiga joylashtiring. `docs` papkasi bo‘lmasa yarating.
2. Claude Code allaqachon `C:\Users\diydorbek\Desktop\uytop` ichida ishlayotgan bo‘lsa, undan chiqmasdan davom eting.
3. 15-bo‘limdagi asosiy promptni nusxalab Claude Code'ga yuboring.
4. Claude birinchi navbatda audit va reja beradi, so‘ng implementatsiyani bosqichma-bosqich bajaradi.
5. Har bir ruxsat so‘rovini diqqat bilan o‘qing. DBni o‘chirish, fayllarni ommaviy o‘chirish yoki xavfli buyruqlarni tasdiqlamang.
6. Claude bajargan ishni real Android emulator yoki telefon va backend bilan sinab ko‘ring.

**Muhim:** “To‘liq ishlab chiqish” bir nechta implementatsiya va test bosqichidan iborat. Natija faqat kod yozilgani bilan emas, ilova build bo‘lishi va real backend bilan asosiy ssenariylar ishlashi bilan tasdiqlanadi.
