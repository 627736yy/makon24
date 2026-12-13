import 'package:flutter/foundation.dart';

import '../models/property.dart';
import '../models/property_filter.dart';
import 'api_service.dart';

/// Server tomonida filtrlangan e'lonlarni sahifama-sahifa yuklaydi.
/// Bosh sahifa va qidiruv ekrani shu klassdan foydalanadi.
class PropertyPager extends ChangeNotifier {
  PropertyPager({this.pageSize = 20});

  final int pageSize;

  PropertyFilter filter = PropertyFilter.empty;
  final List<Property> items = [];
  bool loading = false;
  bool loadingMore = false;
  String? error;
  String? loadMoreError;
  int totalElements = 0;
  bool hasMore = false;
  bool loadedOnce = false;

  int _page = 0;
  int _generation = 0;

  Future<void> refresh([PropertyFilter? newFilter]) async {
    if (newFilter != null) filter = newFilter;
    final generation = ++_generation;
    loading = true;
    error = null;
    loadMoreError = null;
    notifyListeners();
    try {
      final page = await ApiService.getProperties(filter: filter, page: 0, size: pageSize);
      if (generation != _generation) return; // eskirgan javob
      items
        ..clear()
        ..addAll(page.items);
      _page = 0;
      hasMore = !page.last;
      totalElements = page.totalElements;
    } on ApiException catch (e) {
      if (generation != _generation) return;
      error = e.message;
    } finally {
      if (generation == _generation) {
        loading = false;
        loadedOnce = true;
        notifyListeners();
      }
    }
  }

  Future<void> loadMore() async {
    if (loading || loadingMore || !hasMore) return;
    final generation = _generation;
    loadingMore = true;
    loadMoreError = null;
    notifyListeners();
    try {
      final page = await ApiService.getProperties(filter: filter, page: _page + 1, size: pageSize);
      if (generation != _generation) return;
      final known = items.map((e) => e.id).toSet();
      items.addAll(page.items.where((p) => !known.contains(p.id)));
      _page = page.page;
      hasMore = !page.last;
      totalElements = page.totalElements;
    } on ApiException catch (e) {
      if (generation != _generation) return;
      loadMoreError = e.message;
    } finally {
      if (generation == _generation) {
        loadingMore = false;
        notifyListeners();
      }
    }
  }
}
