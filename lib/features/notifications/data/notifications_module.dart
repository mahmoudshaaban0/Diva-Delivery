import 'package:diva_driver/core/constants/env.dart';
import 'package:diva_driver/core/networking/api_consumer.dart';
import 'package:diva_driver/core/networking/network_info.dart';
import 'package:diva_driver/features/notifications/data/datasources/fake_notifications_data_source.dart';
import 'package:diva_driver/features/notifications/data/datasources/notifications_data_source.dart';
import 'package:injectable/injectable.dart';

@module
abstract class NotificationsModule {
  /// Uses the offline [FakeNotificationsDataSource] until `BASE_URL` and
  /// `NOTIFICATIONS_ENDPOINT` are configured.
  @lazySingleton
  NotificationsDataSource notificationsDataSource(
    ApiConsumer apiConsumer,
    NetworkInfo networkInfo,
  ) => Env.baseUrl.isEmpty || Env.notificationsEndpoint.isEmpty
      ? FakeNotificationsDataSource(networkInfo)
      : NotificationsDataSource(apiConsumer);
}
