import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uytop/core/api_config.dart';
import 'package:uytop/services/api_service.dart';

DioException _response(int code, Object? data) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: options, statusCode: code, data: data),
  );
}

void main() {
  test('server xabari va maydon xatolari o‘zbekcha ko‘rsatiladi', () {
    final e = ApiException.from(_response(400, {
      'success': false,
      'message': 'Narx musbat boʻlishi kerak.',
      'errors': {'price': 'Narx musbat boʻlishi kerak.'},
    }));
    expect(e.message, 'Narx musbat boʻlishi kerak.');
    expect(e.statusCode, 400);
    expect(e.fieldErrors['price'], isNotNull);
  });

  test('xabarsiz javoblar uchun tushunarli matn', () {
    expect(ApiException.from(_response(401, null)).isUnauthorized, isTrue);
    expect(ApiException.from(_response(403, '')).message, 'Bu amal uchun ruxsat yoʻq.');
    expect(ApiException.from(_response(404, null)).message, 'Maʼlumot topilmadi.');
    expect(ApiException.from(_response(500, '<html>')).message, contains('Serverda xatolik'));
  });

  test('tarmoq va timeout xatolari', () {
    final options = RequestOptions(path: '/x');
    final offline = ApiException.from(
      DioException(requestOptions: options, type: DioExceptionType.connectionError),
    );
    expect(offline.isNetwork, isTrue);
    expect(offline.message, contains('bogʻlanib boʻlmadi'));
    // Telefonda qaysi manzilga ulanilayotgani ko'rinadi.
    expect(offline.message, contains(ApiConfig.serverOrigin));

    final timeout = ApiException.from(
      DioException(requestOptions: options, type: DioExceptionType.receiveTimeout),
    );
    expect(timeout.message, contains('javob bermadi'));
  });

  test('noma’lum xato ham ilovani qulatmaydi', () {
    expect(ApiException.from(StateError('x')).message, contains('Kutilmagan'));
  });
}
