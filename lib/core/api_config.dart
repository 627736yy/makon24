import 'package:flutter/foundation.dart';

/// Backend manzili.
///
/// Ishga tushirishda `--dart-define=API_BASE_URL=...` bilan beriladi:
/// - Web (backend shu kompyuterda): `http://localhost:8080/api`
/// - Android emulator: `http://10.0.2.2:8080/api` (emulator ichida `localhost` — emulatorning o‘zi)
/// - Haqiqiy telefon: `http://<kompyuter LAN IP>:8080/api` (bir xil Wi‑Fi tarmog‘ida)
///
/// Berilmasa, platformaga qarab yuqoridagi development qiymatlari tanlanadi.
class ApiConfig {
  ApiConfig._();

  static const String _fromEnvironment = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    final configured = _fromEnvironment.trim();
    if (configured.isNotEmpty) {
      return configured.endsWith('/')
          ? configured.substring(0, configured.length - 1)
          : configured;
    }
    if (kIsWeb) return 'http://localhost:8080/api';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080/api';
    }
    return 'http://localhost:8080/api';
  }

  /// `http://host:port` — rasm kabi nisbiy yo‘llarni to‘ldirish uchun.
  static String get serverOrigin {
    final uri = Uri.parse(baseUrl);
    return uri.hasPort
        ? '${uri.scheme}://${uri.host}:${uri.port}'
        : '${uri.scheme}://${uri.host}';
  }

  /// Backend qaytargan rasm manzilini ishlatishga tayyor URL'ga aylantiradi.
  /// Bo‘sh yoki yaroqsiz qiymat uchun `null` (UI placeholder ko‘rsatadi).
  static String? resolveMediaUrl(String? url) {
    if (url == null) return null;
    final value = url.trim();
    if (value.isEmpty || value == 'null') return null;
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }
    return value.startsWith('/')
        ? '$serverOrigin$value'
        : '$serverOrigin/$value';
  }
}
