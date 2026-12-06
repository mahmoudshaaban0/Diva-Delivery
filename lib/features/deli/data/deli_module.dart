import 'package:injectable/injectable.dart';
import 'package:limitless_code_template/core/networking/api_consumer.dart';
import 'package:limitless_code_template/features/deli/data/datasources/deli_data_source.dart';

/// Registers the data source with injectable (run build_runner after
/// generating).
///
/// To work without a backend, add a `FakeDeliDataSource`
/// (implements [DeliDataSource]) and return it while
/// `Env.baseUrl.isEmpty`, like `ProfileModule`.
@module
abstract class DeliModule {
  @lazySingleton
  DeliDataSource deliDataSource(ApiConsumer apiConsumer) =>
      DeliDataSource(apiConsumer);
}
