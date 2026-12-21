import 'package:diva_driver/core/constants/env.dart';
import 'package:diva_driver/core/networking/api_consumer.dart';
import 'package:diva_driver/core/networking/network_info.dart';
import 'package:diva_driver/core/uploads/upload_data_source.dart';
import 'package:diva_driver/features/profile/data/datasources/fake_profile_data_source.dart';
import 'package:diva_driver/features/profile/data/datasources/profile_data_source.dart';
import 'package:injectable/injectable.dart';

@module
abstract class ProfileModule {
  /// Uses the offline [FakeProfileDataSource] until `BASE_URL`,
  /// `PROFILE_ENDPOINT` and `UPLOAD_ENDPOINT` (the photo) are configured.
  @lazySingleton
  ProfileDataSource profileDataSource(
    ApiConsumer apiConsumer,
    UploadDataSource uploadDataSource,
    NetworkInfo networkInfo,
  ) =>
      Env.baseUrl.isEmpty ||
          Env.profileEndpoint.isEmpty ||
          Env.uploadEndpoint.isEmpty
      ? FakeProfileDataSource(networkInfo)
      : ProfileDataSource(apiConsumer, uploadDataSource);
}
