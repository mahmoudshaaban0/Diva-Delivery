/// Result of a successful "start day".
///
/// Payload (`result` of `/api/courier/start-day`):
/// `{"success": true, "moved": 2}`, where `moved` is the number of orders
/// handed to the courier. The server sends no start time, so it falls back
/// to now (the home reload right after brings `day_started_at`).
class StartDayResponseModel {
  const StartDayResponseModel({
    required this.startedAt,
    required this.ordersCount,
  });

  StartDayResponseModel.fromJson(Map<String, dynamic> json)
    : startedAt =
          DateTime.tryParse(json['started_at'] as String? ?? '')?.toLocal() ??
          DateTime.now(),
      ordersCount = (json['moved'] as num?)?.toInt() ?? 0;

  final DateTime startedAt;

  /// Orders handed to the courier, now "with the captain".
  final int ordersCount;

  Map<String, dynamic> toJson() => {
    'started_at': startedAt.toUtc().toIso8601String(),
    'moved': ordersCount,
  };
}
