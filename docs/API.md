# Makon24 REST API

Asosiy manzil: `{API_BASE_URL}` — masalan `http://localhost:8080/api` (web), `http://10.0.2.2:8080/api` (Android emulator), `http://192.168.x.x:8080/api` (haqiqiy telefon).

- Format: JSON (UTF-8). Rasm yuklash: `multipart/form-data`.
- Autentifikatsiya: `Authorization: Bearer <JWT>` (login javobidagi `token`). Token muddati — 24 soat (`JWT_EXPIRATION_MS`).
- Sanalar: ISO-8601 (`2026-12-11T01:21:35.123`), server vaqti (Asia/Tashkent).
- 🔓 — token shart emas; 🔒 — token majburiy.

## Xato formati

Barcha xatolar bir xil ko'rinishda qaytadi:

```json
{ "success": false, "status": 400, "message": "Narx musbat bo'lishi kerak.", "errors": { "price": "Narx musbat bo'lishi kerak." } }
```

| Kod | Ma'nosi |
|---|---|
| 400 | Validatsiya / noto'g'ri parametr (`errors` — maydonlar bo'yicha) |
| 401 | Token yo'q, yaroqsiz yoki muddati tugagan — mijoz qayta login qilishi kerak |
| 403 | Ruxsat yo'q (masalan, boshqa foydalanuvchining e'loni) |
| 404 | Topilmadi (begona murojaat ham 404 qaytaradi — mavjudligi oshkor qilinmaydi) |
| 409 | Ziddiyat (telefon raqam band) |
| 413 | Fayl juda katta |
| 500 | Kutilmagan xato (stack trace mijozga chiqmaydi) |

Yaroqsiz token ommaviy (🔓) so'rovlarni bloklamaydi — ular anonim sifatida bajariladi.

## Enum qiymatlari

| Maydon | Qiymatlar |
|---|---|
| `propertyType` | `SALE` (sotuv), `RENT` (ijara) |
| `category` | `APARTMENT` (kvartira), `HOUSE` (hovli/uy), `OFFICE` (ofis), `LAND` (yer uchastkasi), `COMMERCIAL` (tijorat) |
| e'lon `status` | `ACTIVE` (faol), `INACTIVE` (vaqtincha yopilgan), `SOLD` (sotilgan/berilgan) |
| murojaat `status` | `NEW` (yangi), `IN_PROGRESS` (ko'rib chiqilmoqda), `ANSWERED` (javob berildi), `CLOSED` (yakunlandi) |

Qiymatlar katta-kichik harfga sezgir emas (`rent` = `RENT`).

---

## Auth

### `POST /auth/register` 🔓
```json
{ "fullName": "Ali Valiyev", "phone": "+998 90 123 45 67", "password": "kamida8belgi" }
```
- `fullName` 2–100, `password` 8–72 belgi.
- Telefon normallashtiriladi: faqat raqamlar; 9 xonali bo'lsa `998` qo'shiladi → `998901234567`.

Javob `201`: `{ "success": true, "message": "...", "user": User }`. Band raqam → `409`.

### `POST /auth/login` 🔓
```json
{ "phone": "998901234567", "password": "..." }
```
Javob `200`: `{ "success": true, "message": "...", "token": "eyJ...", "user": User }`. Noto'g'ri → `401`, bloklangan → `403`.

### Logout
Server tomonida sessiya yo'q (stateless JWT). Mijoz tokenni o'chiradi.

## Foydalanuvchi

`User`: `{ "id": 1, "fullName": "...", "phone": "998...", "role": "CLIENT", "createdAt": "..." }`

| Metod | Yo'l | | Tavsif |
|---|---|---|---|
| GET | `/users/me` | 🔒 | `{ success, user }` — joriy foydalanuvchi (sessiyani tekshirish uchun) |
| PUT | `/users/me` | 🔒 | `{ "fullName": "..." }` → `{ success, message, user }` |

## E'lonlar

`Property`:
```json
{
  "id": 3, "title": "...", "description": "...", "price": 950000000.00,
  "propertyType": "SALE", "category": "APARTMENT", "address": "...", "city": "Urganch",
  "rooms": 3, "area": 82.0, "latitude": 41.55, "longitude": 60.63,
  "status": "ACTIVE", "ownerId": 2, "ownerName": "Ali Valiyev",
  "createdAt": "...", "updatedAt": "...",
  "imageUrl": "http://<host>/uploads/properties/uuid.jpg",
  "images": [ { "id": 1, "url": "http://<host>/uploads/properties/uuid.jpg" } ],
  "favorite": false
}
```
- `imageUrl` — birinchi yuklangan rasm; rasm bo'lmasa `null` (mijoz placeholder ko'rsatadi).
- Rasm URL'idagi host so'rov kelgan hostdan olinadi (yoki `PUBLIC_BASE_URL`).
- `favorite` — token bilan so'ralganda joriy foydalanuvchi uchun.
- Egasining telefon raqami ommaga berilmaydi — aloqa murojaat orqali.

| Metod | Yo'l | | Tavsif |
|---|---|---|---|
| GET | `/properties` | 🔓 | Faol e'lonlar, filtr + sahifalash (pastda) |
| GET | `/properties/cities` | 🔓 | Faol e'lonlardagi shaharlar: `["Urganch", "Xiva"]` |
| GET | `/properties/map` | 🔓 | Koordinatasi bor faol e'lonlar (max 500): `[{id,title,price,propertyType,category,city,address,latitude,longitude,imageUrl}]` |
| GET | `/properties/{id}` | 🔓 | Tafsilot. Nofaol e'lonni faqat egasi ko'radi, boshqalarga `404` |
| GET | `/properties/my` | 🔒 | Joriy foydalanuvchining barcha e'lonlari (har qanday holatda) |
| POST | `/properties` | 🔒 | Yaratish → `201 Property` |
| PUT | `/properties/{id}` | 🔒 egasi | To'liq yangilash → `Property` |
| PATCH | `/properties/{id}/status` | 🔒 egasi | `{ "status": "SOLD" }` → `Property` |
| DELETE | `/properties/{id}` | 🔒 egasi | Rasmlar (fayl+yozuv), sevimlilar va murojaatlar bilan birga o'chiradi |

### Yaratish / yangilash tanasi
```json
{
  "title": "3 xonali kvartira", "description": "...", "price": 650000000,
  "propertyType": "SALE", "category": "APARTMENT",
  "address": "Al-Xorazmiy ko'chasi 12", "city": "Urganch",
  "rooms": 3, "area": 85.5, "latitude": 41.55, "longitude": 60.63
}
```
Majburiy: `title` (≤150), `description` (≤3000), `price` (>0), `propertyType`, `category`, `address` (≤200), `city` (≤100). Ixtiyoriy: `rooms` (0–100), `area` (>0), `latitude` (−90..90) va `longitude` (−180..180) — ikkalasi birga beriladi.

### `GET /properties` parametrlari (hammasi ixtiyoriy)
| Parametr | Misol | Tavsif |
|---|---|---|
| `q` | `kvartira` | Sarlavha, shahar, manzil, tavsif bo'yicha qidiruv |
| `city` | `Urganch` | Aniq shahar (harf registriga sezgir emas) |
| `propertyType` | `SALE` | |
| `category` | `HOUSE` | |
| `minPrice`, `maxPrice` | `100000000` | |
| `minRooms`, `maxRooms` | `2` | |
| `minArea`, `maxArea` | `60` | |
| `sort` | `newest` \| `price_asc` \| `price_desc` | Standart: `newest` |
| `page` | `0` | 0 dan boshlanadi |
| `size` | `20` | Maks. 50 |

Javob:
```json
{ "content": [Property], "page": 0, "size": 20, "totalElements": 3, "totalPages": 1, "last": true }
```

## E'lon rasmlari

| Metod | Yo'l | | Tavsif |
|---|---|---|---|
| GET | `/properties/{id}/images` | 🔓 | `[{ id, url }]` (yuklanish tartibida) |
| POST | `/properties/{id}/images` | 🔒 egasi | `multipart/form-data`, maydon nomi `files` (bir nechta). Javob: `[{ id, url }]` |
| DELETE | `/properties/{id}/images/{imageId}` | 🔒 egasi | Yozuv va faylni o'chiradi |

Qoidalar:
- JPG, PNG, WEBP — tur **fayl imzosi (magic bytes)** bo'yicha aniqlanadi, mijoz yuborgan `Content-Type` yoki fayl nomiga ishonilmaydi.
- Har bir fayl ≤ 10 MB, bitta so'rov ≤ 60 MB, bitta e'longa jami ≤ 10 rasm.
- "Hammasi yoki hech biri": bitta yaroqsiz fayl bo'lsa, hech narsa saqlanmaydi.
- Fayl nomi serverda `UUID.ext` qilib yaratiladi.
- Fayllar `GET /uploads/properties/{fayl}` orqali ommaviy beriladi.

## Sevimlilar (server tomonida, akkauntga bog'langan)

| Metod | Yo'l | | Tavsif |
|---|---|---|---|
| GET | `/favorites` | 🔒 | `[Property]` — oxirgi qo'shilgani birinchi |
| GET | `/favorites/ids` | 🔒 | `[4, 3]` |
| PUT | `/favorites/{propertyId}` | 🔒 | Qo'shish (idempotent) → `{ success, favorite: true, message }` |
| DELETE | `/favorites/{propertyId}` | 🔒 | Olib tashlash (idempotent) → `{ success, favorite: false, message }` |

## Murojaatlar

`Inquiry`:
```json
{
  "id": 1, "propertyId": 4, "propertyTitle": "...", "propertyImageUrl": "http://.../x.jpg",
  "senderId": 5, "senderName": "Mijoz Vali", "contactPhone": "998901112233",
  "ownerId": 2, "ownerName": "Ali Valiyev",
  "message": "Uyni ko'rish mumkinmi?", "status": "ANSWERED", "reply": "Ha, ertaga keling",
  "createdAt": "...", "updatedAt": "..."
}
```

| Metod | Yo'l | | Tavsif |
|---|---|---|---|
| POST | `/inquiries` | 🔒 | `{ "propertyId": 4, "message": "5–1000 belgi", "contactPhone": "ixtiyoriy" }` → `201 Inquiry`. O'z e'loniga yoki nofaol e'longa — `400`. `contactPhone` berilmasa, yuboruvchining raqami olinadi |
| GET | `/inquiries/sent` | 🔒 | Men yuborgan murojaatlar |
| GET | `/inquiries/received` | 🔒 | Mening e'lonlarimga kelgan murojaatlar |
| GET | `/inquiries/received/new-count` | 🔒 | `{ "count": 2 }` — yangi (NEW) murojaatlar soni |
| GET | `/inquiries/{id}` | 🔒 | Faqat yuboruvchi yoki e'lon egasi; boshqalarga `404` |
| PATCH | `/inquiries/{id}/status` | 🔒 egasi | `{ "status": "ANSWERED", "reply": "ixtiyoriy, ≤1000" }` → `Inquiry` |

## Xizmat

| Metod | Yo'l | | Tavsif |
|---|---|---|---|
| GET | `/test` | 🔓 | `{ success: true, message: "Makon24 Backend ishlayapti!" }` |
