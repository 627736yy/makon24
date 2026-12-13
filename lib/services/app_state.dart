import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import 'api_service.dart';

enum SessionStatus { unknown, authenticated, unauthenticated }

/// Sessiya holati: ilova ochilganda tokenni tekshiradi, login/logout va 401'ni boshqaradi.
class SessionController extends ChangeNotifier {
  SessionController._() {
    ApiService.onUnauthorized = _handleUnauthorized;
  }

  static final SessionController instance = SessionController._();

  SessionStatus status = SessionStatus.unknown;
  AppUser? user;

  /// Login ekranida bir marta ko'rsatiladigan xabar (masalan, sessiya tugagani).
  String? notice;

  bool get isAuthenticated => status == SessionStatus.authenticated;

  Future<void> restore() async {
    final token = await ApiService.readToken();
    if (token == null || token.isEmpty) {
      _set(SessionStatus.unauthenticated, null);
      return;
    }
    try {
      final me = await ApiService.me();
      await ApiService.cacheUser(me);
      _set(SessionStatus.authenticated, me);
      _afterLogin();
    } on ApiException catch (e) {
      if (e.isUnauthorized || e.statusCode == 403 || e.statusCode == 404) {
        await ApiService.clearSession();
        notice = 'Sessiya muddati tugagan. Iltimos, qayta kiring.';
        _set(SessionStatus.unauthenticated, null);
      } else {
        // Tarmoq yo'q: saqlangan foydalanuvchi bilan davom etamiz; ekranlar xato/qayta urinishni ko'rsatadi.
        final cached = await ApiService.readCachedUser();
        if (cached != null) {
          _set(SessionStatus.authenticated, cached);
          _afterLogin();
        } else {
          await ApiService.clearSession();
          _set(SessionStatus.unauthenticated, null);
        }
      }
    }
  }

  Future<void> login(String phone, String password) async {
    final loggedIn = await ApiService.login(phone, password);
    notice = null;
    _set(SessionStatus.authenticated, loggedIn);
    _afterLogin();
  }

  Future<void> logout({String? message}) async {
    await ApiService.clearSession();
    FavoritesController.instance.clear();
    InquiryBadgeController.instance.clear();
    notice = message;
    _set(SessionStatus.unauthenticated, null);
  }

  void updateUser(AppUser updated) {
    user = updated;
    notifyListeners();
  }

  void _handleUnauthorized() {
    if (status == SessionStatus.authenticated) {
      logout(message: 'Sessiya muddati tugagan. Iltimos, qayta kiring.');
    }
  }

  void _afterLogin() {
    FavoritesController.instance.load();
    InquiryBadgeController.instance.refresh();
  }

  void _set(SessionStatus newStatus, AppUser? newUser) {
    status = newStatus;
    user = newUser;
    notifyListeners();
  }
}

/// Server tomonidagi sevimlilar (akkauntga bog'langan). Barcha ekranlar shu holatni ko'radi.
class FavoritesController extends ChangeNotifier {
  FavoritesController._();

  static final FavoritesController instance = FavoritesController._();

  final Set<int> _ids = {};
  final Set<int> _pending = {};

  /// Sevimlilar ro'yxati o'zgarganini bildiruvchi hisoblagich (sevimlilar ekrani qayta yuklaydi).
  int version = 0;

  bool isFavorite(int id) => _ids.contains(id);
  bool isPending(int id) => _pending.contains(id);

  Future<void> load() async {
    try {
      final ids = await ApiService.getFavoriteIds();
      _ids
        ..clear()
        ..addAll(ids);
      version++;
      notifyListeners();
    } catch (_) {
      // Tarmoq xatosi: keyingi urinishda yangilanadi.
    }
  }

  /// Optimistik almashtirish; xato bo'lsa holat qaytariladi va xabar qaytadi.
  Future<String?> toggle(int id) async {
    if (id <= 0 || _pending.contains(id)) return null;
    final wasFavorite = _ids.contains(id);
    _pending.add(id);
    wasFavorite ? _ids.remove(id) : _ids.add(id);
    notifyListeners();
    try {
      if (wasFavorite) {
        await ApiService.removeFavorite(id);
      } else {
        await ApiService.addFavorite(id);
      }
      version++;
      return null;
    } on ApiException catch (e) {
      wasFavorite ? _ids.add(id) : _ids.remove(id);
      return e.message;
    } finally {
      _pending.remove(id);
      notifyListeners();
    }
  }

  void clear() {
    _ids.clear();
    _pending.clear();
    version++;
    notifyListeners();
  }
}

/// Kelgan yangi murojaatlar soni (profil belgisi uchun).
class InquiryBadgeController extends ChangeNotifier {
  InquiryBadgeController._();

  static final InquiryBadgeController instance = InquiryBadgeController._();

  int newCount = 0;

  Future<void> refresh() async {
    try {
      final count = await ApiService.getNewInquiryCount();
      if (count != newCount) {
        newCount = count;
        notifyListeners();
      }
    } catch (_) {}
  }

  void clear() {
    newCount = 0;
    notifyListeners();
  }
}

/// E'lonlar o'zgarganda (yaratish/tahrirlash/o'chirish) ro'yxatlarni yangilash uchun signal.
class PropertyEvents extends ChangeNotifier {
  PropertyEvents._();

  static final PropertyEvents instance = PropertyEvents._();

  void changed() => notifyListeners();
}
