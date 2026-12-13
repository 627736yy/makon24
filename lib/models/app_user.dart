import 'json_utils.dart';

class AppUser {
  final int id;
  final String fullName;
  final String phone;
  final String role;

  const AppUser({
    required this.id,
    required this.fullName,
    required this.phone,
    this.role = 'CLIENT',
  });

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: asInt(json['id']) ?? 0,
        fullName: asString(json['fullName']),
        phone: asString(json['phone']),
        role: asString(json['role'], 'CLIENT'),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'phone': phone,
        'role': role,
      };

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
    return parts.take(2).map((e) => e[0].toUpperCase()).join();
  }
}
