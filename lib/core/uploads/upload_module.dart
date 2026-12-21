import 'package:diva_driver/core/networking/api_consumer.dart';
import 'package:diva_driver/core/uploads/upload_data_source.dart';
import 'package:injectable/injectable.dart';

@module
abstract class UploadModule {
  /// Shared by the features that send photos or PDFs. Their modules keep
  /// their fake data source until `UPLOAD_ENDPOINT` is set, so this one
  /// needs no fake.
  @lazySingleton
  UploadDataSource uploadDataSource(ApiConsumer apiConsumer) =>
      UploadDataSource(apiConsumer);
}
