import 'package:limitless_code_template/features/home/data/models/announcement_model.dart';
import 'package:limitless_code_template/features/home/data/models/warehouse_model.dart';

/// Courier home summary: the JSON-RPC `result` of `POST /api/courier/home`.
/// ```json
/// {
///   "courier": {"name": "waqas", "city": ""},
///   "total_orders": 0, "total_collected": 0, "new_orders": 0,
///   "completed_orders": 0, "canceled_orders": 0
/// }
/// ```
/// `new_orders` ([pendingOrders]) is "new" before the day starts and "with
/// the captain" after it.
///
/// NOTE: the API doesn't send `day_started_at`, `delivered_today`,
/// `assigned_today`, `warehouse` or `announcements` yet: the day reads as
/// not started, [warehouse] is null and the lists are empty.
class HomeResponseModel {
  const HomeResponseModel({
    required this.courierName,
    required this.area,
    required this.totalCollected,
    required this.totalOrders,
    required this.cancelledOrders,
    required this.completedOrders,
    required this.pendingOrders,
    required this.deliveredToday,
    required this.assignedToday,
    this.warehouse,
    this.dayStartedAt,
    this.announcements = const [],
  });

  HomeResponseModel.fromJson(Map<String, dynamic> json)
    : courierName =
          (json['courier'] as Map<String, dynamic>?)?['name'] as String? ?? '',
      area =
          (json['courier'] as Map<String, dynamic>?)?['city'] as String? ?? '',
      totalCollected = json['total_collected'] as num? ?? 0,
      totalOrders = (json['total_orders'] as num?)?.toInt() ?? 0,
      cancelledOrders = (json['canceled_orders'] as num?)?.toInt() ?? 0,
      completedOrders = (json['completed_orders'] as num?)?.toInt() ?? 0,
      pendingOrders = (json['new_orders'] as num?)?.toInt() ?? 0,
      deliveredToday = (json['delivered_today'] as num?)?.toInt() ?? 0,
      assignedToday = (json['assigned_today'] as num?)?.toInt() ?? 0,
      dayStartedAt = DateTime.tryParse(json['day_started_at'] as String? ?? '')
          ?.toLocal(),
      warehouse = json['warehouse'] is Map<String, dynamic>
          ? WarehouseModel.fromJson(json['warehouse'] as Map<String, dynamic>)
          : null,
      announcements = [
        for (final item in json['announcements'] as List<dynamic>? ?? [])
          AnnouncementModel.fromJson(item as Map<String, dynamic>),
      ];

  final String courierName;
  final String area;
  final num totalCollected;
  final int totalOrders;
  final int cancelledOrders;
  final int completedOrders;
  final int pendingOrders;
  final int deliveredToday;
  final int assignedToday;

  /// Null while the day hasn't started.
  final DateTime? dayStartedAt;

  /// The start-of-day warehouse; null until the API sends one (the range
  /// pill is hidden and the card says no warehouse is assigned).
  final WarehouseModel? warehouse;
  final List<AnnouncementModel> announcements;

  bool get isDayStarted => dayStartedAt != null;

  Map<String, dynamic> toJson() => {
    'courier': {'name': courierName, 'city': area},
    'total_collected': totalCollected,
    'total_orders': totalOrders,
    'canceled_orders': cancelledOrders,
    'completed_orders': completedOrders,
    'new_orders': pendingOrders,
    'delivered_today': deliveredToday,
    'assigned_today': assignedToday,
    'day_started_at': dayStartedAt?.toUtc().toIso8601String(),
    'warehouse': warehouse?.toJson(),
    'announcements': [for (final a in announcements) a.toJson()],
  };
}
