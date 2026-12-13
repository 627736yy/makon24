import '../core/api_config.dart';
import '../core/formatters.dart';
import 'json_utils.dart';

/// Mijozning e'lon egasiga murojaati.
class Inquiry {
  final int id;
  final int propertyId;
  final String propertyTitle;
  final String? propertyImageUrl;
  final int senderId;
  final String senderName;
  final String contactPhone;
  final int ownerId;
  final String ownerName;
  final String message;
  final String status;
  final String? reply;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Inquiry({
    required this.id,
    required this.propertyId,
    required this.propertyTitle,
    this.propertyImageUrl,
    required this.senderId,
    required this.senderName,
    required this.contactPhone,
    required this.ownerId,
    required this.ownerName,
    required this.message,
    required this.status,
    this.reply,
    this.createdAt,
    this.updatedAt,
  });

  factory Inquiry.fromJson(Map<String, dynamic> json) => Inquiry(
        id: asInt(json['id']) ?? 0,
        propertyId: asInt(json['propertyId']) ?? 0,
        propertyTitle: asString(json['propertyTitle'], 'Oʻchirilgan eʼlon'),
        propertyImageUrl: ApiConfig.resolveMediaUrl(asNullableString(json['propertyImageUrl'])),
        senderId: asInt(json['senderId']) ?? 0,
        senderName: asString(json['senderName'], 'Foydalanuvchi'),
        contactPhone: asString(json['contactPhone']),
        ownerId: asInt(json['ownerId']) ?? 0,
        ownerName: asString(json['ownerName'], 'Eʼlon egasi'),
        message: asString(json['message']),
        status: asString(json['status'], 'NEW'),
        reply: asNullableString(json['reply']),
        createdAt: asDate(json['createdAt']),
        updatedAt: asDate(json['updatedAt']),
      );

  String get statusLabel => Labels.inquiryStatus(status);
}
