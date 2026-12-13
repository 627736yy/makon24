import '../core/api_config.dart';
import '../core/formatters.dart';
import 'json_utils.dart';

class PropertyImage {
  final int id;
  final String url;

  const PropertyImage({required this.id, required this.url});

  static PropertyImage? fromJson(Map<String, dynamic> json) {
    final url = ApiConfig.resolveMediaUrl(asNullableString(json['url'] ?? json['imageUrl']));
    if (url == null) return null;
    return PropertyImage(id: asInt(json['id']) ?? 0, url: url);
  }
}

/// Backenddagi e'lon (`PropertyResponse`) modeli.
class Property {
  final int id;
  final String title;
  final String description;
  final double? price;
  final String propertyType;
  final String category;
  final String address;
  final String city;
  final int? rooms;
  final double? area;
  final double? latitude;
  final double? longitude;
  final String status;
  final int? ownerId;
  final String? ownerName;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? imageUrl;
  final List<PropertyImage> images;
  final bool favorite;

  const Property({
    required this.id,
    required this.title,
    this.description = '',
    this.price,
    this.propertyType = '',
    this.category = '',
    this.address = '',
    this.city = '',
    this.rooms,
    this.area,
    this.latitude,
    this.longitude,
    this.status = 'ACTIVE',
    this.ownerId,
    this.ownerName,
    this.createdAt,
    this.updatedAt,
    this.imageUrl,
    this.images = const [],
    this.favorite = false,
  });

  factory Property.fromJson(Map<String, dynamic> json) {
    final images = asMapList(json['images'])
        .map(PropertyImage.fromJson)
        .whereType<PropertyImage>()
        .toList();
    final primary = ApiConfig.resolveMediaUrl(asNullableString(json['imageUrl'])) ??
        (images.isEmpty ? null : images.first.url);

    return Property(
      id: asInt(json['id']) ?? 0,
      title: asString(json['title'], 'Nomsiz eʼlon'),
      description: asString(json['description']),
      price: asDouble(json['price']),
      propertyType: asString(json['propertyType']),
      category: asString(json['category']),
      address: asString(json['address']),
      city: asString(json['city']),
      rooms: asInt(json['rooms']),
      area: asDouble(json['area']),
      latitude: asDouble(json['latitude']),
      longitude: asDouble(json['longitude']),
      status: asString(json['status'], 'ACTIVE'),
      ownerId: asInt(json['ownerId']),
      ownerName: asNullableString(json['ownerName']),
      createdAt: asDate(json['createdAt']),
      updatedAt: asDate(json['updatedAt']),
      imageUrl: primary,
      images: images,
      favorite: asBool(json['favorite']),
    );
  }

  /// Galereya: rasmlar ro'yxati bo'sh bo'lsa ham asosiy rasm ko'rsatiladi.
  List<String> get galleryUrls {
    if (images.isNotEmpty) return images.map((e) => e.url).toList();
    return imageUrl == null ? const [] : [imageUrl!];
  }

  bool get hasLocation {
    final lat = latitude;
    final lng = longitude;
    return lat != null && lng != null && lat.abs() <= 90 && lng.abs() <= 180 &&
        !(lat == 0 && lng == 0);
  }

  bool get isActive => status == 'ACTIVE';

  String get typeLabel => Labels.propertyType(propertyType);
  String get categoryLabel => Labels.category(category);
  String get statusLabel => Labels.propertyStatus(status);
  String get priceLabel => Formatters.price(price, propertyType: propertyType);

  String get locationLabel {
    final parts = [city, address].where((e) => e.trim().isNotEmpty).toList();
    return parts.join(', ');
  }

  Property copyWith({bool? favorite, String? status}) => Property(
        id: id,
        title: title,
        description: description,
        price: price,
        propertyType: propertyType,
        category: category,
        address: address,
        city: city,
        rooms: rooms,
        area: area,
        latitude: latitude,
        longitude: longitude,
        status: status ?? this.status,
        ownerId: ownerId,
        ownerName: ownerName,
        createdAt: createdAt,
        updatedAt: updatedAt,
        imageUrl: imageUrl,
        images: images,
        favorite: favorite ?? this.favorite,
      );
}

class PropertyPage {
  final List<Property> items;
  final int page;
  final int totalPages;
  final int totalElements;
  final bool last;

  const PropertyPage({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.totalElements,
    required this.last,
  });

  factory PropertyPage.fromJson(Object? data) {
    // Eski format (oddiy ro'yxat) bilan ham mos.
    if (data is List) {
      final items = asMapList(data).map(Property.fromJson).toList();
      return PropertyPage(
          items: items, page: 0, totalPages: 1, totalElements: items.length, last: true);
    }
    final json = asMap(data);
    final items = asMapList(json['content']).map(Property.fromJson).toList();
    return PropertyPage(
      items: items,
      page: asInt(json['page']) ?? 0,
      totalPages: asInt(json['totalPages']) ?? 1,
      totalElements: asInt(json['totalElements']) ?? items.length,
      last: json['last'] == null ? true : asBool(json['last']),
    );
  }
}
