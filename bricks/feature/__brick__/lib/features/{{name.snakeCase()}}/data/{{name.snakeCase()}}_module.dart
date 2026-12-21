import 'package:injectable/injectable.dart';
import 'package:diva_driver/core/networking/api_consumer.dart';
import 'package:diva_driver/features/{{name.snakeCase()}}/data/datasources/{{name.snakeCase()}}_data_source.dart';

/// Registers the data source with injectable (run build_runner after
/// generating).
///
/// To work without a backend, add a `Fake{{name.pascalCase()}}DataSource`
/// (implements [{{name.pascalCase()}}DataSource]) and return it while
/// `Env.baseUrl.isEmpty`, like `ProfileModule`.
@module
abstract class {{name.pascalCase()}}Module {
  @lazySingleton
  {{name.pascalCase()}}DataSource {{name.camelCase()}}DataSource(ApiConsumer apiConsumer) =>
      {{name.pascalCase()}}DataSource(apiConsumer);
}
