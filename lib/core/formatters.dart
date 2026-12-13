/// Narx, maydon, sana va enum qiymatlarini o‘zbekcha ko‘rinishga keltirish.
class Labels {
  Labels._();

  static const propertyTypes = {'SALE': 'Sotuv', 'RENT': 'Ijara'};

  static const categories = {
    'APARTMENT': 'Kvartira',
    'HOUSE': 'Hovli / uy',
    'OFFICE': 'Ofis',
    'LAND': 'Yer uchastkasi',
    'COMMERCIAL': 'Tijorat',
  };

  static const propertyStatuses = {
    'ACTIVE': 'Faol',
    'INACTIVE': 'Yopilgan',
    'SOLD': 'Sotilgan / berilgan',
  };

  static const inquiryStatuses = {
    'NEW': 'Yangi',
    'IN_PROGRESS': 'Koʻrib chiqilmoqda',
    'ANSWERED': 'Javob berildi',
    'CLOSED': 'Yakunlandi',
  };

  static const sorts = {
    'newest': 'Eng yangilari',
    'price_asc': 'Arzonroq avval',
    'price_desc': 'Qimmatroq avval',
  };

  static String propertyType(String? value) =>
      propertyTypes[value] ?? (value ?? '');

  static String category(String? value) => categories[value] ?? (value ?? '');

  static String propertyStatus(String? value) =>
      propertyStatuses[value] ?? (value ?? '');

  static String inquiryStatus(String? value) =>
      inquiryStatuses[value] ?? (value ?? '');
}

class Formatters {
  Formatters._();

  /// 650000000 -> "650 000 000"
  static String groupDigits(num value) {
    final isNegative = value < 0;
    final whole = value.abs().truncate().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      if (i > 0 && (whole.length - i) % 3 == 0) buffer.write(' ');
      buffer.write(whole[i]);
    }
    final fraction = value.abs() - value.abs().truncate();
    var result = buffer.toString();
    if (fraction > 0.004) {
      result += ',${(fraction * 100).round().toString().padLeft(2, '0')}';
    }
    return isNegative ? '-$result' : result;
  }

  /// Ijara uchun "/ oy" qo‘shiladi.
  static String price(num? value, {String? propertyType}) {
    if (value == null) return 'Narx koʻrsatilmagan';
    final suffix = propertyType == 'RENT' ? ' soʻm / oy' : ' soʻm';
    return '${groupDigits(value)}$suffix';
  }

  static String area(num? value) {
    if (value == null) return '—';
    final text = value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(1);
    return '$text m²';
  }

  static String rooms(int? value) => value == null ? '—' : '$value xona';

  static String date(DateTime? value) {
    if (value == null) return '';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(value.day)}.${two(value.month)}.${value.year} '
        '${two(value.hour)}:${two(value.minute)}';
  }

  /// 998901234567 -> "+998 90 123 45 67"
  static String phone(String? value) {
    if (value == null || value.isEmpty) return '';
    final d = value.replaceAll(RegExp(r'\D'), '');
    if (d.length == 12 && d.startsWith('998')) {
      return '+998 ${d.substring(3, 5)} ${d.substring(5, 8)} '
          '${d.substring(8, 10)} ${d.substring(10)}';
    }
    return value;
  }

  /// "650 000 000" yoki "650,5" -> 650000000 / 650.5; noto‘g‘ri bo‘lsa null.
  static double? parseNumber(String? raw) {
    if (raw == null) return null;
    final cleaned = raw.trim().replaceAll(RegExp(r'[\s ]'), '').replaceAll(',', '.');
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }
}
