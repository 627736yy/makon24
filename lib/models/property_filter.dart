import '../core/formatters.dart';

/// Qidiruv filtrlari — serverga `GET /properties` parametrlari sifatida yuboriladi.
class PropertyFilter {
  final String query;
  final String? city;
  final String? propertyType;
  final String? category;
  final double? minPrice;
  final double? maxPrice;
  final int? minRooms;
  final double? minArea;
  final double? maxArea;
  final String sort;

  const PropertyFilter({
    this.query = '',
    this.city,
    this.propertyType,
    this.category,
    this.minPrice,
    this.maxPrice,
    this.minRooms,
    this.minArea,
    this.maxArea,
    this.sort = 'newest',
  });

  static const empty = PropertyFilter();

  Map<String, dynamic> toQuery() {
    String fmt(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();
    return {
      if (query.trim().isNotEmpty) 'q': query.trim(),
      if (city != null && city!.isNotEmpty) 'city': city,
      if (propertyType != null) 'propertyType': propertyType,
      if (category != null) 'category': category,
      if (minPrice != null) 'minPrice': fmt(minPrice!),
      if (maxPrice != null) 'maxPrice': fmt(maxPrice!),
      if (minRooms != null) 'minRooms': minRooms,
      if (minArea != null) 'minArea': fmt(minArea!),
      if (maxArea != null) 'maxArea': fmt(maxArea!),
      'sort': sort,
    };
  }

  /// Ekranda ko'rsatiladigan faol filtrlar (matn qidiruvi va saralashdan tashqari).
  List<ActiveFilter> get activeFilters {
    final list = <ActiveFilter>[];
    if (propertyType != null) {
      list.add(ActiveFilter('type', Labels.propertyType(propertyType)));
    }
    if (category != null) list.add(ActiveFilter('category', Labels.category(category)));
    if (city != null && city!.isNotEmpty) list.add(ActiveFilter('city', city!));
    if (minPrice != null || maxPrice != null) {
      final from = minPrice == null ? '' : Formatters.groupDigits(minPrice!);
      final to = maxPrice == null ? '' : Formatters.groupDigits(maxPrice!);
      list.add(ActiveFilter('price', 'Narx: $from – $to'));
    }
    if (minRooms != null) list.add(ActiveFilter('rooms', '$minRooms+ xona'));
    if (minArea != null || maxArea != null) {
      final from = minArea == null ? '' : Formatters.groupDigits(minArea!);
      final to = maxArea == null ? '' : Formatters.groupDigits(maxArea!);
      list.add(ActiveFilter('area', 'Maydon: $from – $to m²'));
    }
    if (sort != 'newest') list.add(ActiveFilter('sort', Labels.sorts[sort] ?? sort));
    return list;
  }

  bool get hasActiveFilters => activeFilters.isNotEmpty;

  PropertyFilter withQuery(String value) => _copy(query: value);

  PropertyFilter without(String key) {
    switch (key) {
      case 'type':
        return _copy(clearType: true);
      case 'category':
        return _copy(clearCategory: true);
      case 'city':
        return _copy(clearCity: true);
      case 'price':
        return _copy(clearPrice: true);
      case 'rooms':
        return _copy(clearRooms: true);
      case 'area':
        return _copy(clearArea: true);
      case 'sort':
        return _copy(sort: 'newest');
    }
    return this;
  }

  /// Matn qidiruvini saqlab, qolgan filtrlarni tozalaydi.
  PropertyFilter cleared() => PropertyFilter(query: query);

  PropertyFilter _copy({
    String? query,
    String? sort,
    bool clearType = false,
    bool clearCategory = false,
    bool clearCity = false,
    bool clearPrice = false,
    bool clearRooms = false,
    bool clearArea = false,
  }) {
    return PropertyFilter(
      query: query ?? this.query,
      city: clearCity ? null : city,
      propertyType: clearType ? null : propertyType,
      category: clearCategory ? null : category,
      minPrice: clearPrice ? null : minPrice,
      maxPrice: clearPrice ? null : maxPrice,
      minRooms: clearRooms ? null : minRooms,
      minArea: clearArea ? null : minArea,
      maxArea: clearArea ? null : maxArea,
      sort: sort ?? this.sort,
    );
  }
}

class ActiveFilter {
  final String key;
  final String label;

  const ActiveFilter(this.key, this.label);
}
