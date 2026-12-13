"""Makon24: 20 ta DEMO e'lonni LOKAL backend API orqali yaratadi.

Faqat standart kutubxona. Ishga tushirish (backend ishlab turgan bo'lishi kerak):
    DEMO_PASSWORD='...' python seed_demo_listings.py [--api http://localhost:8080]

- Demo ega akkaunti yo'q bo'lsa ro'yxatdan o'tkaziladi, bor bo'lsa login qilinadi.
- Rasmlar Unsplash'dan yuklab olinadi (Unsplash License — bepul foydalanish) va
  loyihaning o'z upload endpoint'i (POST /api/properties/{id}/images) orqali saqlanadi.
- Xavfsizlik uchun faqat localhost/127.0.0.1 manziliga ruxsat beriladi.
"""
import argparse
import json
import os
import sys
import urllib.error
import urllib.request
import uuid
from pathlib import Path
from urllib.parse import urlparse

HERE = Path(__file__).resolve().parent
DEMO_PHONE = "998000000024"  # "00" operator kodi mavjud emas: haqiqiy raqam emas
DEMO_NAME = "Makon24 Demo (namuna e'lonlar)"
DEMO_NOTE = ("\n\n— DEMO E'LON: ilovani sinash uchun yaratilgan namuna. "
             "Bu haqiqiy sotuv yoki ijara taklifi emas.")
UNSPLASH = "https://images.unsplash.com/photo-{}?w=1280&q=75&fm=jpg&fit=max"


def request(method, url, token=None, body=None, content_type="application/json"):
    headers = {"Accept": "application/json"}
    if token:
        headers["Authorization"] = f"Bearer {token}"
    if body is not None:
        headers["Content-Type"] = content_type
        if content_type == "application/json":
            body = json.dumps(body).encode("utf-8")
    req = urllib.request.Request(url, data=body, method=method, headers=headers)
    try:
        with urllib.request.urlopen(req, timeout=60) as resp:
            return resp.status, json.loads(resp.read().decode("utf-8") or "null")
    except urllib.error.HTTPError as e:
        return e.code, json.loads(e.read().decode("utf-8") or "null")


def download(photo_id, cache):
    cache.mkdir(parents=True, exist_ok=True)
    target = cache / f"{photo_id}.jpg"
    if not target.exists() or target.stat().st_size == 0:
        req = urllib.request.Request(UNSPLASH.format(photo_id), headers={"User-Agent": "makon24-demo-seed"})
        with urllib.request.urlopen(req, timeout=60) as resp:
            target.write_bytes(resp.read())
    data = target.read_bytes()
    if data[:3] != b"\xff\xd8\xff" or len(data) < 10_000:
        raise RuntimeError(f"Rasm yaroqsiz: {photo_id}")
    return data


def multipart(files):
    boundary = uuid.uuid4().hex
    parts = []
    for name, data in files:
        parts.append(
            f"--{boundary}\r\nContent-Disposition: form-data; name=\"files\"; filename=\"{name}\"\r\n"
            f"Content-Type: image/jpeg\r\n\r\n".encode() + data + b"\r\n")
    parts.append(f"--{boundary}--\r\n".encode())
    return b"".join(parts), f"multipart/form-data; boundary={boundary}"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--api", default="http://localhost:8080")
    ap.add_argument("--cache", default=str(HERE / ".image-cache"))
    args = ap.parse_args()

    if urlparse(args.api).hostname not in ("localhost", "127.0.0.1"):
        sys.exit("Faqat LOKAL backendga ruxsat beriladi.")
    password = os.environ.get("DEMO_PASSWORD")
    if not password or len(password) < 8:
        sys.exit("DEMO_PASSWORD (kamida 8 belgi) environment o'zgaruvchisini bering.")

    api = args.api.rstrip("/")
    status, _ = request("POST", f"{api}/api/auth/register",
                        body={"fullName": DEMO_NAME, "phone": DEMO_PHONE, "password": password})
    print("register:", status)
    status, login = request("POST", f"{api}/api/auth/login", body={"phone": DEMO_PHONE, "password": password})
    if status != 200:
        sys.exit(f"Login muvaffaqiyatsiz: {status} {login}")
    token, owner_id = login["token"], login["user"]["id"]
    print("demo owner id:", owner_id)

    listings = json.loads((HERE / "listings.json").read_text(encoding="utf-8"))
    all_ids = [i for item in listings for i in item["images"]]
    if len(all_ids) != len(set(all_ids)):
        sys.exit("Bitta rasm bir nechta e'longa biriktirilgan.")

    created = []
    for item in listings:
        images = [(f"{pid}.jpg", download(pid, Path(args.cache))) for pid in item["images"]]
        body = {k: v for k, v in item.items() if k != "images"}
        body["description"] = body["description"] + DEMO_NOTE
        status, prop = request("POST", f"{api}/api/properties", token, body)
        if status != 201:
            sys.exit(f"E'lon yaratilmadi ({item['title']}): {status} {prop}")
        data, ctype = multipart(images)
        status, imgs = request("POST", f"{api}/api/properties/{prop['id']}/images", token, data, ctype)
        if status not in (200, 201):
            sys.exit(f"Rasm yuklanmadi (e'lon {prop['id']}): {status} {imgs}")
        created.append(prop["id"])
        print(f"#{prop['id']:>3} {item['city']:<10} {item['category']:<10} {item['propertyType']:<4} "
              f"{len(imgs)} rasm  {item['title']}")
    print(f"Jami yaratildi: {len(created)} ta e'lon, ega id={owner_id}")


if __name__ == "__main__":
    main()
