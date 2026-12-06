import 'package:limitless_code_template/core/constants/env.dart';
import 'package:limitless_code_template/core/error/exceptions.dart';
import 'package:limitless_code_template/core/networking/api_consumer.dart';
import 'package:limitless_code_template/features/deli/data/models/deli_response_model.dart';

/// Deli API. Endpoints come from `env/<flavor>.json` (the
/// brick added `DELI_ENDPOINT` there and on `Env`).
///
/// NOTE: payloads are assumptions until the API contract is shared. Assumed
/// envelope: `{"success": bool, "message": String?, "data": {...}}`.
/// `DioConsumer` doesn't throw for 4xx, so failures are read from `success`.
///
/// Rules: no `static const _endpoint` strings and no private helpers here;
/// repeat the parsing inside each method.
class DeliDataSource {
  DeliDataSource(this.apiConsumer);
  final ApiConsumer apiConsumer;

  Future<DeliResponseModel> getDeli() async {
    final response = await apiConsumer.get(Env.deliEndpoint);
    final json = response as Map<String, dynamic>? ?? {};
    if (json['success'] == false) {
      throw BadRequestException(json['message'] as String?);
    }
    return DeliResponseModel.fromJson(
      json['data'] as Map<String, dynamic>? ?? {},
    );
  }
}
