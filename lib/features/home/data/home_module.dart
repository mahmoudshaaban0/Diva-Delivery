import 'package:diva_driver/core/constants/env.dart';
import 'package:diva_driver/core/networking/api_consumer.dart';
import 'package:diva_driver/core/networking/network_info.dart';
import 'package:diva_driver/features/home/data/datasources/fake_home_data_source.dart';
import 'package:diva_driver/features/home/data/datasources/home_data_source.dart';
import 'package:injectable/injectable.dart';

@module
abstract class HomeModule {
  /// Uses the offline [FakeHomeDataSource] until `BASE_URL` and
  /// `HOME_ENDPOINT` are configured.
  @lazySingleton
  HomeDataSource homeDataSource(
    ApiConsumer apiConsumer,
    NetworkInfo networkInfo,
  ) => Env.baseUrl.isEmpty || Env.homeEndpoint.isEmpty
      ? FakeHomeDataSource(networkInfo)
      : HomeDataSource(apiConsumer);
}
