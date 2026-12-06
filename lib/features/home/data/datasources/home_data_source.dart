import 'package:limitless_code_template/core/constants/env.dart';
import 'package:limitless_code_template/core/error/exceptions.dart';
import 'package:limitless_code_template/core/networking/api_consumer.dart';
import 'package:limitless_code_template/features/home/data/models/home_response_model.dart';
import 'package:limitless_code_template/features/home/data/models/start_day_response_model.dart';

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

  /// NOTE: contract not shared yet (still the old `data` envelope).
  ///
  /// The server checks the position against the warehouse geofence. Outside
  /// it, the response is `success: false` with `data.distance_km`.
  Future<StartDayResponseModel> startDay({
    required double latitude,
    required double longitude,
  }) async {
    final response = await apiConsumer.post(
      Env.startDayEndpoint,
      body: {'latitude': latitude, 'longitude': longitude},
    );
    final json = response as Map<String, dynamic>? ?? {};
    final data = json['data'] as Map<String, dynamic>? ?? {};
    if (json['success'] == false) {
      final distance = data['distance_km'] as num?;
      if (distance != null) {
        throw OutOfWarehouseRangeException(
          distanceKm: distance.toDouble(),
          message: json['message'] as String?,
        );
      }
      throw BadRequestException(json['message'] as String?);
    }
    return StartDayResponseModel.fromJson(data);
  }
}
