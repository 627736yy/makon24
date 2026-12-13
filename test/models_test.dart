import 'package:flutter_test/flutter_test.dart';
import 'package:uytop/core/api_config.dart';
import 'package:uytop/core/formatters.dart';
import 'package:uytop/models/inquiry.dart';
import 'package:uytop/models/property.dart';
import 'package:uytop/models/property_filter.dart';

void main() {
  group('Property.fromJson', () {
    test('backend javobini to‘liq o‘qiydi va asosiy rasmni saqlaydi', () {
      final p = Property.fromJson({
        'id': 3,
        'title': '2 xonali kvartira',
        'description': 'Tavsif',
        'price': 950000000.00,
        'propertyType': 'SALE',
        'category': 'APARTMENT',
        'address': 'Al-Xorazmiy 1',
        'city': 'Urganch',
        'rooms': 3,
        'area': 82,
        'latitude': 41.55,
        'longitude': 60.63,
        'status': 'ACTIVE',
        'ownerId': 2,
        'ownerName': 'Ali',
        'createdAt': '2026-12-07T16:02:31.661753',
        'imageUrl': 'http://10.0.2.2:8080/uploads/properties/a.jpg',
        'images': [
          {'id': 1, 'url': 'http://10.0.2.2:8080/uploads/properties/a.jpg'},
          {'id': 2, 'url': '/uploads/properties/b.jpg'},
        ],
        'favorite': true,
      });

      expect(p.id, 3);
      expect(p.price, 950000000);
      expect(p.area, 82.0);
      expect(p.imageUrl, 'http://10.0.2.2:8080/uploads/properties/a.jpg');
      expect(p.images, hasLength(2));
      expect(p.images[1].url, '${ApiConfig.serverOrigin}/uploads/properties/b.jpg');
      expect(p.favorite, isTrue);
      expect(p.hasLocation, isTrue);
      expect(p.typeLabel, 'Sotuv');
      expect(p.categoryLabel, 'Kvartira');
      expect(p.createdAt, DateTime(2026, 12, 7, 16, 2, 31, 661, 753));
    });

    test('rasm yo‘q bo‘lsa begona (fallback) rasm qo‘yilmaydi', () {
      final p = Property.fromJson({'id': 1, 'title': 'Rasmsiz', 'imageUrl': null, 'images': []});
      expect(p.imageUrl, isNull);
      expect(p.galleryUrls, isEmpty);
    });

    test('null va noto‘g‘ri turlar ilovani qulatmaydi', () {
      final p = Property.fromJson({
        'id': '7',
        'title': null,
        'price': 'abc',
        'rooms': null,
        'latitude': 41.0,
        'longitude': null,
        'images': 'noto‘g‘ri',
      });
      expect(p.id, 7);
      expect(p.title, 'Nomsiz eʼlon');
      expect(p.price, isNull);
      expect(p.hasLocation, isFalse);
      expect(p.images, isEmpty);
      expect(p.priceLabel, 'Narx koʻrsatilmagan');
    });

    test('imageUrl bo‘sh, lekin images bor bo‘lsa birinchisi asosiy', () {
      final p = Property.fromJson({
        'id': 1,
        'title': 'x',
        'images': [
          {'id': 5, 'url': '/uploads/properties/first.png'},
        ],
      });
      expect(p.imageUrl, '${ApiConfig.serverOrigin}/uploads/properties/first.png');
    });
  });

  group('PropertyPage', () {
    test('sahifalangan javob', () {
      final page = PropertyPage.fromJson({
        'content': [
          {'id': 1, 'title': 'a'},
          {'id': 2, 'title': 'b'},
        ],
        'page': 0,
        'size': 2,
        'totalElements': 5,
        'totalPages': 3,
        'last': false,
      });
      expect(page.items.map((e) => e.id), [1, 2]);
      expect(page.totalElements, 5);
      expect(page.last, isFalse);
    });

    test('eski format (oddiy ro‘yxat) bilan mos', () {
      final page = PropertyPage.fromJson([
        {'id': 1, 'title': 'a'},
      ]);
      expect(page.items, hasLength(1));
      expect(page.last, isTrue);
    });
  });

  group('ApiConfig.resolveMediaUrl', () {
    test('absolyut URL o‘zgarmaydi, nisbiy yo‘l serverga bog‘lanadi', () {
      expect(ApiConfig.resolveMediaUrl('https://cdn.uz/a.jpg'), 'https://cdn.uz/a.jpg');
      expect(ApiConfig.resolveMediaUrl('/uploads/x.jpg'), '${ApiConfig.serverOrigin}/uploads/x.jpg');
      expect(ApiConfig.resolveMediaUrl('uploads/x.jpg'), '${ApiConfig.serverOrigin}/uploads/x.jpg');
      expect(ApiConfig.resolveMediaUrl(''), isNull);
      expect(ApiConfig.resolveMediaUrl(null), isNull);
      expect(ApiConfig.resolveMediaUrl('null'), isNull);
    });

    test('baseUrl oxirida /api bor va slash bilan tugamaydi', () {
      expect(ApiConfig.baseUrl.endsWith('/api'), isTrue);
      expect(ApiConfig.serverOrigin.endsWith('/api'), isFalse);
    });
  });

  group('PropertyFilter', () {
    test('faqat berilgan parametrlar yuboriladi', () {
      const filter = PropertyFilter(
        query: ' kvartira ',
        propertyType: 'RENT',
        minPrice: 1000000,
        minRooms: 2,
        sort: 'price_asc',
      );
      expect(filter.toQuery(), {
        'q': 'kvartira',
        'propertyType': 'RENT',
        'minPrice': '1000000',
        'minRooms': 2,
        'sort': 'price_asc',
      });
    });

    test('faol filtrlar, bittasini olib tashlash va tozalash', () {
      const filter = PropertyFilter(
        query: 'uy',
        category: 'HOUSE',
        city: 'Xiva',
        minPrice: 100,
        maxPrice: 500,
      );
      expect(filter.activeFilters.map((e) => e.key), ['category', 'city', 'price']);
      final withoutCity = filter.without('city');
      expect(withoutCity.city, isNull);
      expect(withoutCity.category, 'HOUSE');
      final cleared = filter.cleared();
      expect(cleared.query, 'uy');
      expect(cleared.hasActiveFilters, isFalse);
    });
  });

  group('Formatters', () {
    test('narx guruhlanadi, ijarada oylik', () {
      expect(Formatters.groupDigits(650000000), '650 000 000');
      expect(Formatters.groupDigits(1000), '1 000');
      expect(Formatters.groupDigits(999), '999');
      expect(Formatters.price(5000000, propertyType: 'RENT'), '5 000 000 soʻm / oy');
      expect(Formatters.price(850000000, propertyType: 'SALE'), '850 000 000 soʻm');
    });

    test('raqamni kiritishdan o‘qish', () {
      expect(Formatters.parseNumber('650 000 000'), 650000000);
      expect(Formatters.parseNumber('85,5'), 85.5);
      expect(Formatters.parseNumber('abc'), isNull);
      expect(Formatters.parseNumber(''), isNull);
    });

    test('maydon, telefon, sana', () {
      expect(Formatters.area(85.5), '85.5 m²');
      expect(Formatters.area(90.0), '90 m²');
      expect(Formatters.phone('998901234567'), '+998 90 123 45 67');
      expect(Formatters.date(DateTime(2026, 12, 1, 9, 5)), '01.12.2026 09:05');
    });
  });

  test('Inquiry.fromJson', () {
    final i = Inquiry.fromJson({
      'id': 1,
      'propertyId': 4,
      'propertyTitle': 'Uy',
      'senderId': 5,
      'senderName': 'Vali',
      'contactPhone': '998901112233',
      'ownerId': 2,
      'ownerName': 'Ali',
      'message': 'Salom',
      'status': 'IN_PROGRESS',
      'reply': null,
    });
    expect(i.statusLabel, 'Koʻrib chiqilmoqda');
    expect(i.reply, isNull);
    expect(i.propertyImageUrl, isNull);
  });
}
