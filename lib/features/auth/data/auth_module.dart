import 'package:diva_driver/core/constants/env.dart';
import 'package:diva_driver/core/networking/api_consumer.dart';
import 'package:diva_driver/core/networking/network_info.dart';
import 'package:diva_driver/features/auth/data/datasources/auth_data_source.dart';
import 'package:diva_driver/features/auth/data/datasources/fake_auth_data_source.dart';
import 'package:injectable/injectable.dart';

@module
abstract class AuthModule {
  /// Uses the offline [FakeAuthDataSource] until `BASE_URL` and
  /// `LOGIN_ENDPOINT` are configured
  /// (`--dart-define-from-file=env/<flavor>.json`).
  @lazySingleton
  AuthDataSource authDataSource(
    ApiConsumer apiConsumer,
    NetworkInfo networkInfo,
  ) => Env.baseUrl.isEmpty || Env.loginEndpoint.isEmpty
      ? FakeAuthDataSource(networkInfo)
      : AuthDataSource(apiConsumer);
}
