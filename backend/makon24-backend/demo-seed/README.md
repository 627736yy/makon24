# Makon24 — DEMO e'lonlar

> ⚠️ **Bu papkadagi barcha e'lonlar DEMO (namuna) ma'lumotlaridir.**
> Ular ilovani sinash va ko'rsatish uchun to'qib chiqarilgan. Hech biri haqiqiy sotuv
> yoki ijara taklifi emas: narxlar, manzillar va tavsiflar o'ylab topilgan.
> Ularni haqiqiy obyekt sifatida ko'rsatmang va **production bazaga yuklamang**.

## Nima bor

| Fayl | Vazifasi |
|---|---|
| `listings.json` | 20 ta e'lon: sarlavha, tavsif, narx (so'm), shahar, manzil, xonalar, maydon, koordinatalar, rasmlar |
| `seed_demo_listings.py` | E'lonlarni **lokal** backend API orqali yaratadi (faqat `localhost`/`127.0.0.1`) |

Har bir e'lon tavsifining oxiriga avtomatik ravishda quyidagi qator qo'shiladi:
`— DEMO E'LON: ilovani sinash uchun yaratilgan namuna. Bu haqiqiy sotuv yoki ijara taklifi emas.`

**Ega:** alohida demo akkaunt: `Makon24 Demo (namuna e'lonlar)`, telefon `998000000024`
("00" operator kodi mavjud emas, ya'ni haqiqiy raqam emas). Mavjud foydalanuvchilarga tegilmaydi.

**Tarkib:** 7 ta shahar (Toshkent 5, Samarqand 3, Buxoro 3, Urganch 3, Xiva 2, Nukus 2, Farg'ona 2);
6 ta kvartira, 5 ta hovli uy, 2 ta ofis, 2 ta yer uchastkasi, 5 ta tijorat obyekti; 14 ta sotuv, 6 ta ijara.

**Rasmlar:** [Unsplash](https://unsplash.com) fotolari ([Unsplash License](https://unsplash.com/license):
bepul, tijoriy maqsadda ham foydalanish mumkin). Ular O'zbekistondagi aniq obyektlarni ko'rsatmaydi.
Skript ularni yuklab oladi va loyihaning o'z endpoint'i (`POST /api/properties/{id}/images`) orqali
`uploads/properties/` papkasiga saqlaydi. Har bir rasm faqat bitta e'longa tegishli (skript buni tekshiradi).

## Ishga tushirish

Backend lokal ishlab turgan bo'lishi kerak:

```bash
DEMO_PASSWORD='kamida-8-belgili-parol' python demo-seed/seed_demo_listings.py --api http://localhost:8080
```

Skript har safar **qo'shimcha** 20 ta e'lon yaratadi va eskilarini o'chirmaydi.
Qayta yuklashdan oldin eski demo e'lonlarni ilovadan yoki SQL orqali o'chiring
(`DELETE FROM properties WHERE owner_id = <demo id>` buyrug'i rasmlar, sevimlilar va
murojaatlarni FK `ON DELETE CASCADE` orqali o'chiradi, rasm fayllarini esa qo'lda o'chirish kerak).
