import 'package:limitless_code_template/core/formatters/phone_formatter.dart';
import 'package:limitless_code_template/features/profile/data/models/vehicle_model.dart';

/// The courier's profile (Figma Flow 07 "الملف الشخصي" / "المعلومات
/// الشخصية").
///
/// Reads `result.profile` of `POST /api/courier/profile`:
/// ```json
/// {
///   "name": "waqas", "email": "waqas@expertspartners.com",
///   "phone": "+966 58 329 4311", "city": "", "country": "",
///   "photo_url": "https://…/web/image/res.partner/21763/image_128",
///   "lang": "en_US", "warehouse": null, "supervisor": null,
///   "vehicles": [{"id": 2, "name": "test vehicle",
///                 "vehicle_number": "1212", "vehicle_type": "car"}]
/// }
/// ```
/// The API doesn't send `code`, `on_duty`, `joined_at` or `open_orders`
/// yet: they stay empty / null / 0 and the UI hides what depends on them.
/// `warehouse` / `supervisor` may come as a name or as `{"name": …}`.
class ProfileResponseModel {
  const ProfileResponseModel({
    required this.name,
    required this.code,
    required this.phone,
    required this.email,
    required this.warehouse,
    required this.supervisor,
    required this.vehicle,
    required this.joinedAt,
    this.photoUrl,
    this.isOnDuty,
    this.openOrders = 0,
    this.city = '',
    this.country = '',
    this.lang,
    this.vehicles = const [],
  });

  factory ProfileResponseModel.fromJson(Map<String, dynamic> json) {
    final warehouse = json['warehouse'];
    final supervisor = json['supervisor'];
    final vehicles = (json['vehicles'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(VehicleModel.fromJson)
        .toList();
    final photoUrl = json['photo_url'];
    return ProfileResponseModel(
      name: json['name'] as String? ?? '',
      code: json['code'] as String? ?? '',
      phone: PhoneFormatter.saudiNational(json['phone'] as String? ?? ''),
      email: json['email'] as String? ?? '',
      // Odoo sends `false` for an empty field.
      photoUrl: photoUrl is String && photoUrl.isNotEmpty ? photoUrl : null,
      isOnDuty: json['on_duty'] as bool?,
      warehouse: warehouse is Map<String, dynamic>
          ? warehouse['name'] as String? ?? ''
          : warehouse is String
          ? warehouse
          : '',
      supervisor: supervisor is Map<String, dynamic>
          ? supervisor['name'] as String? ?? ''
          : supervisor is String
          ? supervisor
          : '',
      vehicle: vehicles
          .map((v) => [v.name, v.number].where((s) => s.isNotEmpty).join(' · '))
          .join('\n'),
      vehicles: vehicles,
      joinedAt: DateTime.tryParse(json['joined_at'] as String? ?? ''),
      openOrders: (json['open_orders'] as num?)?.toInt() ?? 0,
      city: json['city'] as String? ?? '',
      country: json['country'] as String? ?? '',
      lang: json['lang'] as String?,
    );
  }

  final String name;

  /// Courier number without the `#` (e.g. `DRV-0142`); empty when the API
  /// doesn't send one (hidden in the UI).
  final String code;

  /// Saudi national number without the country code (e.g. `551234567`).
  final String phone;
  final String email;

  /// Uploaded photo (a URL, or a local file path right after an upload);
  /// null shows the initials.
  final String? photoUrl;

  /// "في الخدمة": the courier's day is running. Null when the API doesn't
  /// say (the pill is hidden).
  final bool? isOnDuty;
  final String warehouse;
  final String supervisor;

  /// Display text of [vehicles]: `name · plate`, one per line.
  final String vehicle;
  final List<VehicleModel> vehicles;
  final DateTime? joinedAt;
  final String city;
  final String country;

  /// Odoo language code (`en_US` / `ar_001`).
  final String? lang;

  /// Orders still being delivered (or cash not handed in). Logging out with
  /// any shows the "لديك طلبات مفتوحة" warning.
  final int openOrders;

  bool get hasOpenOrders => openOrders > 0;

  /// [photoUrl] can't be cleared through a `copyWith` with nullable
  /// arguments, so the photo has its own copy method.
  ProfileResponseModel withPhoto(String? photoUrl) => ProfileResponseModel(
    name: name,
    code: code,
    phone: phone,
    email: email,
    photoUrl: photoUrl,
    isOnDuty: isOnDuty,
    warehouse: warehouse,
    supervisor: supervisor,
    vehicle: vehicle,
    vehicles: vehicles,
    joinedAt: joinedAt,
    openOrders: openOrders,
    city: city,
    country: country,
    lang: lang,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'code': code,
    'phone': phone,
    'email': email,
    'photo_url': photoUrl,
    'on_duty': isOnDuty,
    'warehouse': warehouse,
    'supervisor': supervisor,
    'vehicles': vehicles.map((v) => v.toJson()).toList(),
    'joined_at': joinedAt?.toIso8601String(),
    'open_orders': openOrders,
    'city': city,
    'country': country,
    'lang': lang,
  };
}
