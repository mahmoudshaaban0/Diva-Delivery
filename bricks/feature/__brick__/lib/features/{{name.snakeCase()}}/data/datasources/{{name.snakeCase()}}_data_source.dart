import 'package:limitless_code_template/core/constants/env.dart';
import 'package:limitless_code_template/core/error/exceptions.dart';
import 'package:limitless_code_template/core/networking/api_consumer.dart';
import 'package:limitless_code_template/features/{{name.snakeCase()}}/data/models/{{name.snakeCase()}}_response_model.dart';

/// {{name.titleCase()}} API. Endpoints come from `env/<flavor>.json` (the
/// brick added `{{name.constantCase()}}_ENDPOINT` there and on `Env`).
///
/// NOTE: payloads are assumptions until the API contract is shared. Assumed
/// envelope: `{"success": bool, "message": String?, "data": {...}}`.
/// `DioConsumer` doesn't throw for 4xx, so failures are read from `success`.
///
/// Rules: no `static const _endpoint` strings and no private helpers here;
/// repeat the parsing inside each method.
class {{name.pascalCase()}}DataSource {
  {{name.pascalCase()}}DataSource(this.apiConsumer);
  final ApiConsumer apiConsumer;

  Future<{{name.pascalCase()}}ResponseModel> get{{name.pascalCase()}}() async {
    final response = await apiConsumer.get(Env.{{name.camelCase()}}Endpoint);
    final json = response as Map<String, dynamic>? ?? {};
    if (json['success'] == false) {
      throw BadRequestException(json['message'] as String?);
    }
    return {{name.pascalCase()}}ResponseModel.fromJson(
      json['data'] as Map<String, dynamic>? ?? {},
    );
  }
}
