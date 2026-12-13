import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../core/api_config.dart';
import '../models/app_user.dart';
import '../models/inquiry.dart';
import '../models/json_utils.dart';
import '../models/property.dart';
import '../models/property_filter.dart';

/// Foydalanuvchiga ko'rsatiladigan, o'zbekcha xabarli API xatosi.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, String> fieldErrors;

  const ApiException(this.message, {this.statusCode, this.fieldErrors = const {}});

  /// Server bilan aloqa yo'q. Manzil ko'rsatiladi — telefonda noto'g'ri IP yoki Firewall'ni aniqlash oson bo'ladi.
  factory ApiException.offline() => ApiException(
        'Server bilan bogʻlanib boʻlmadi (${ApiConfig.serverOrigin}). '
        'Backend ishlayotganini va telefon kompyuter bilan bir tarmoqda (hotspot/Wi‑Fi) ekanini tekshiring.',
      );

  bool get isUnauthorized => statusCode == 401;
  bool get isNetwork => statusCode == null;

  @override
  String toString() => message;

  static ApiException from(Object error) {
    if (error is ApiException) return error;
    if (error is DioException) return _fromDio(error);
    return const ApiException('Kutilmagan xatolik yuz berdi. Qayta urinib koʻring.', statusCode: -1);
  }

  static ApiException _fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(
            'Server javob bermadi. Internet aloqasini tekshirib, qayta urinib koʻring.');
      case DioExceptionType.connectionError:
        return ApiException.offline();
      case DioExceptionType.cancel:
        return const ApiException('Soʻrov bekor qilindi.');
      case DioExceptionType.badCertificate:
        return const ApiException('Server sertifikati ishonchsiz.');
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        break;
    }

    final response = e.response;
    if (response == null) {
      return ApiException.offline();
    }
    final code = response.statusCode ?? 0;
    final data = response.data;
    String? serverMessage;
    final fields = <String, String>{};
    if (data is Map) {
      final message = data['message'];
      if (message is String && message.trim().isNotEmpty) serverMessage = message;
      final errors = data['errors'];
      if (errors is Map) {
        errors.forEach((k, v) => fields[k.toString()] = v.toString());
      }
    }
    final fallback = switch (code) {
      400 => 'Kiritilgan maʼlumotlarni tekshiring.',
      401 => 'Sessiya muddati tugagan. Iltimos, qayta kiring.',
      403 => 'Bu amal uchun ruxsat yoʻq.',
      404 => 'Maʼlumot topilmadi.',
      409 => 'Bu maʼlumot allaqachon mavjud.',
      413 => 'Fayl hajmi juda katta.',
      >= 500 => 'Serverda xatolik yuz berdi. Keyinroq urinib koʻring.',
      _ => 'Soʻrovni bajarib boʻlmadi (kod $code).',
    };
    return ApiException(serverMessage ?? fallback, statusCode: code, fieldErrors: fields);
  }
}

/// Backend bilan ishlashning yagona nuqtasi.
class ApiService {
  ApiService._();

  static const _tokenKey = 'jwt_token';
  static const _userKey = 'current_user';

  static const FlutterSecureStorage storage = FlutterSecureStorage();

  /// 401 javob kelganda chaqiriladi (sessiya tugaydi). SessionController o'rnatadi.
  static void Function()? onUnauthorized;

  static String? _token;
  static bool _tokenLoaded = false;

  static final Dio dio = _createDio();

  static Dio _createDio() {
    final client = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 60),
        headers: {'Accept': 'application/json'},
      ),
    );
    client.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await readToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          final hadToken = error.requestOptions.headers.containsKey('Authorization');
          final isAuthCall = error.requestOptions.path.startsWith('/auth/');
          if (error.response?.statusCode == 401 && hadToken && !isAuthCall) {
            onUnauthorized?.call();
          }
          handler.next(error);
        },
      ),
    );
    return client;
  }

  static Future<T> _call<T>(Future<T> Function() request) async {
    try {
      return await request();
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  // ---------------- Sessiya ----------------

  static Future<String?> readToken() async {
    if (_tokenLoaded) return _token;
    try {
      _token = await storage.read(key: _tokenKey);
    } catch (_) {
      _token = null;
    }
    _tokenLoaded = true;
    return _token;
  }

  static Future<AppUser?> readCachedUser() async {
    try {
      final raw = await storage.read(key: _userKey);
      if (raw == null) return null;
      return AppUser.fromJson(asMap(jsonDecode(raw)));
    } catch (_) {
      return null;
    }
  }

  static Future<void> _saveSession(String token, AppUser user) async {
    _token = token;
    _tokenLoaded = true;
    await storage.write(key: _tokenKey, value: token);
    await storage.write(key: _userKey, value: jsonEncode(user.toJson()));
  }

  static Future<void> cacheUser(AppUser user) async {
    try {
      await storage.write(key: _userKey, value: jsonEncode(user.toJson()));
    } catch (_) {}
  }

  static Future<void> clearSession() async {
    _token = null;
    _tokenLoaded = true;
    try {
      await storage.delete(key: _tokenKey);
      await storage.delete(key: _userKey);
    } catch (_) {}
  }

  // ---------------- Auth / profil ----------------

  static Future<AppUser> login(String phone, String password) => _call(() async {
        final response = await dio.post('/auth/login', data: {'phone': phone, 'password': password});
        final data = asMap(response.data);
        final token = data['token']?.toString();
        if (token == null || token.isEmpty) {
          throw const ApiException('Server token qaytarmadi.');
        }
        final user = AppUser.fromJson(asMap(data['user']));
        await _saveSession(token, user);
        return user;
      });

  static Future<void> register(String fullName, String phone, String password) => _call(() async {
        await dio.post('/auth/register',
            data: {'fullName': fullName, 'phone': phone, 'password': password});
      });

  static Future<AppUser> me() => _call(() async {
        final response = await dio.get('/users/me');
        return AppUser.fromJson(asMap(asMap(response.data)['user']));
      });

  static Future<AppUser> updateProfile(String fullName) => _call(() async {
        final response = await dio.put('/users/me', data: {'fullName': fullName});
        final user = AppUser.fromJson(asMap(asMap(response.data)['user']));
        await cacheUser(user);
        return user;
      });

  // ---------------- E'lonlar ----------------

  static Future<PropertyPage> getProperties({
    PropertyFilter filter = PropertyFilter.empty,
    int page = 0,
    int size = 20,
  }) =>
      _call(() async {
        final response = await dio.get('/properties',
            queryParameters: {...filter.toQuery(), 'page': page, 'size': size});
        return PropertyPage.fromJson(response.data);
      });

  static Future<List<String>> getCities() => _call(() async {
        final response = await dio.get('/properties/cities');
        final data = response.data;
        return data is List ? data.map((e) => e.toString()).toList() : <String>[];
      });

  static Future<List<Property>> getMapProperties() => _call(() async {
        final response = await dio.get('/properties/map');
        return asMapList(response.data).map(Property.fromJson).toList();
      });

  static Future<Property> getProperty(int id) => _call(() async {
        final response = await dio.get('/properties/$id');
        return Property.fromJson(asMap(response.data));
      });

  static Future<List<Property>> getMyProperties() => _call(() async {
        final response = await dio.get('/properties/my');
        return asMapList(response.data).map(Property.fromJson).toList();
      });

  static Future<Property> createProperty(Map<String, dynamic> data) => _call(() async {
        final response = await dio.post('/properties', data: data);
        return Property.fromJson(asMap(response.data));
      });

  static Future<Property> updateProperty(int id, Map<String, dynamic> data) => _call(() async {
        final response = await dio.put('/properties/$id', data: data);
        return Property.fromJson(asMap(response.data));
      });

  static Future<Property> updatePropertyStatus(int id, String status) => _call(() async {
        final response = await dio.patch('/properties/$id/status', data: {'status': status});
        return Property.fromJson(asMap(response.data));
      });

  static Future<void> deleteProperty(int id) => _call(() async {
        await dio.delete('/properties/$id');
      });

  // ---------------- Rasmlar ----------------

  static Future<List<PropertyImage>> uploadPropertyImages(
    int propertyId,
    List<XFile> images, {
    void Function(double progress)? onProgress,
  }) =>
      _call(() async {
        final files = <MultipartFile>[];
        for (final image in images) {
          files.add(MultipartFile.fromBytes(
            await image.readAsBytes(),
            filename: image.name.isEmpty ? 'rasm.jpg' : image.name,
            contentType: _imageMediaType(image),
          ));
        }
        final response = await dio.post(
          '/properties/$propertyId/images',
          data: FormData.fromMap({'files': files}),
          onSendProgress: onProgress == null
              ? null
              : (sent, total) {
                  if (total > 0) onProgress(sent / total);
                },
        );
        return asMapList(response.data)
            .map(PropertyImage.fromJson)
            .whereType<PropertyImage>()
            .toList();
      });

  static DioMediaType _imageMediaType(XFile image) {
    final mime = image.mimeType?.toLowerCase();
    if (mime != null && mime.startsWith('image/')) {
      final parts = mime.split('/');
      return DioMediaType(parts[0], parts[1]);
    }
    final name = image.name.toLowerCase();
    if (name.endsWith('.png')) return DioMediaType('image', 'png');
    if (name.endsWith('.webp')) return DioMediaType('image', 'webp');
    return DioMediaType('image', 'jpeg');
  }

  static Future<List<PropertyImage>> getPropertyImages(int propertyId) => _call(() async {
        final response = await dio.get('/properties/$propertyId/images');
        return asMapList(response.data)
            .map(PropertyImage.fromJson)
            .whereType<PropertyImage>()
            .toList();
      });

  static Future<void> deletePropertyImage(int propertyId, int imageId) => _call(() async {
        await dio.delete('/properties/$propertyId/images/$imageId');
      });

  // ---------------- Sevimlilar ----------------

  static Future<List<Property>> getFavorites() => _call(() async {
        final response = await dio.get('/favorites');
        return asMapList(response.data).map(Property.fromJson).toList();
      });

  static Future<Set<int>> getFavoriteIds() => _call(() async {
        final response = await dio.get('/favorites/ids');
        final data = response.data;
        return data is List ? data.map(asInt).whereType<int>().toSet() : <int>{};
      });

  static Future<void> addFavorite(int propertyId) => _call(() async {
        await dio.put('/favorites/$propertyId');
      });

  static Future<void> removeFavorite(int propertyId) => _call(() async {
        await dio.delete('/favorites/$propertyId');
      });

  // ---------------- Murojaatlar ----------------

  static Future<Inquiry> sendInquiry({
    required int propertyId,
    required String message,
    String? contactPhone,
  }) =>
      _call(() async {
        final response = await dio.post('/inquiries', data: {
          'propertyId': propertyId,
          'message': message,
          if (contactPhone != null && contactPhone.trim().isNotEmpty) 'contactPhone': contactPhone,
        });
        return Inquiry.fromJson(asMap(response.data));
      });

  static Future<List<Inquiry>> getSentInquiries() => _call(() async {
        final response = await dio.get('/inquiries/sent');
        return asMapList(response.data).map(Inquiry.fromJson).toList();
      });

  static Future<List<Inquiry>> getReceivedInquiries() => _call(() async {
        final response = await dio.get('/inquiries/received');
        return asMapList(response.data).map(Inquiry.fromJson).toList();
      });

  static Future<int> getNewInquiryCount() => _call(() async {
        final response = await dio.get('/inquiries/received/new-count');
        return asInt(asMap(response.data)['count']) ?? 0;
      });

  static Future<Inquiry> updateInquiryStatus(int id, String status, {String? reply}) =>
      _call(() async {
        final response = await dio.patch('/inquiries/$id/status', data: {
          'status': status,
          'reply': ?reply,
        });
        return Inquiry.fromJson(asMap(response.data));
      });
}
