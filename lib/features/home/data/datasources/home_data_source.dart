import 'package:diva_driver/core/constants/env.dart';
import 'package:diva_driver/core/error/exceptions.dart';
import 'package:diva_driver/core/networking/api_consumer.dart';
import 'package:diva_driver/features/home/data/models/home_response_model.dart';
import 'package:diva_driver/features/home/data/models/start_day_response_model.dart';

/// Courier home API (Odoo JSON-RPC, bearer token). Endpoints come from
/// `env/<flavor>.json`.
class HomeDataSource {
  HomeDataSource(this.apiConsumer);
  final ApiConsumer apiConsumer;

  /// `{"params": {}}` → `{"result": {"success": true, "courier": {...},
  /// "total_orders": …}}`.
  Future<HomeResponseModel> getHome() async {
    final response = await apiConsumer.post(
      Env.homeEndpoint,
      body: {'params': <String, dynamic>{}},
    );
    final json = response as Map<String, dynamic>? ?? {};
    final result = json['result'] as Map<String, dynamic>? ?? {};
    if (result['success'] != true) {
      throw BadRequestException(result['error'] as String?);
    }
    return HomeResponseModel.fromJson(result);
  }

  /// `{"params": {"geo_information": {"latitude": …, "longitude": …}}}`.
  ///
  /// → `{"result": {"success": true, "moved": 2}}`. NOTE: the refusal
  /// shape isn't shared yet. The server checks the position
  /// against the warehouse geofence. A refusal that carries `distance_km`
  /// (in `result` or `result.data`) is treated as outside the zone.
  Future<StartDayResponseModel> startDay({
    required double latitude,
    required double longitude,
  }) async {
    final response = await apiConsumer.post(
      Env.startDayEndpoint,
      body: {
        'params': {
          'geo_information': {'latitude': latitude, 'longitude': longitude},
        },
      },
    );
    final json = response as Map<String, dynamic>? ?? {};
    final result = json['result'] as Map<String, dynamic>? ?? {};
    final data = result['data'] as Map<String, dynamic>? ?? result;
    if (result['success'] != true) {
      final distance = (result['distance_km'] ?? data['distance_km']) as num?;
      if (distance != null) {
        throw OutOfWarehouseRangeException(
          distanceKm: distance.toDouble(),
          message: result['error'] as String?,
        );
      }
      throw BadRequestException(result['error'] as String?);
    }
    return StartDayResponseModel.fromJson(data);
  }
}
