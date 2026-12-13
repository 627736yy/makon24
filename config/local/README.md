# Lokal API manzillari

`flutter run --dart-define-from-file=config/local/<fayl>.json` bilan ishlatiladi.

| Fayl | Qachon |
|---|---|
| `phone-hotspot.json` | Telefon kompyuter tarqatayotgan **Windows Mobile Hotspot**ga ulangan. Windows hotspot manzili odatda `192.168.137.1`. |
| `emulator.json` | Android emulator (`10.0.2.2` — emulator ichidan kompyuter). |
| `web.json` | Chrome'da web versiya. |

Telefon va kompyuter oddiy Wi‑Fi routerga ulangan bo'lsa yoki hotspot boshqa IP bersa,
`scripts/local/run-phone.ps1` IP'ni avtomatik aniqlaydi, yoki `phone-hotspot.json`dagi IP'ni
`ipconfig` ko'rsatgan manzilga almashtiring. Bu fayllarda maxfiy ma'lumot yo'q.
