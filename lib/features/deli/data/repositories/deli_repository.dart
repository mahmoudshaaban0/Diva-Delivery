import 'package:diva_driver/core/error/exceptions.dart';
import 'package:diva_driver/core/networking/result.dart';
import 'package:diva_driver/core/utility/logger.dart';
import 'package:diva_driver/features/deli/data/datasources/deli_data_source.dart';
import 'package:diva_driver/features/deli/data/models/deli_response_model.dart';
import 'package:injectable/injectable.dart';

/// Rules: never throws, and no private helpers; each method has its own
/// `try` / `on ServerException` / `on FormatException` / `on Exception`.
@lazySingleton
class DeliRepository {
  DeliRepository(this.deliDataSource);
  final DeliDataSource deliDataSource;

  /// Never throws: returns [Success] with the data or [Error] with the
  /// exception (a [ServerException] subclass).
  Future<Result<DeliResponseModel>> getDeli() async {
    try {
      final data = await deliDataSource.getDeli();
      return Success(data);
    } on ServerException catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return Error(e);
    } on FormatException catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return const Error(
        BadRequestException('Invalid data received from server.'),
      );
    } on Exception catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return Error(ServerException(e.toString()));
    }
  }
}
