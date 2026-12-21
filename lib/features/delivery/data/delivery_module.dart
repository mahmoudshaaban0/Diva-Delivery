import 'package:diva_driver/core/constants/env.dart';
import 'package:diva_driver/core/networking/api_consumer.dart';
import 'package:diva_driver/core/networking/network_info.dart';
import 'package:diva_driver/core/uploads/upload_data_source.dart';
import 'package:diva_driver/features/delivery/data/datasources/delivery_data_source.dart';
import 'package:diva_driver/features/delivery/data/datasources/fake_delivery_data_source.dart';
import 'package:injectable/injectable.dart';

@module
abstract class DeliveryModule {
  /// Uses the [FakeDeliveryDataSource] until `BASE_URL` and every delivery
  /// endpoint (reasons, go to customer, arrived, no answer, refused,
  /// collect payment, delivered) and `UPLOAD_ENDPOINT` (the photos) are
  /// configured.
  @lazySingleton
  DeliveryDataSource deliveryDataSource(
    ApiConsumer apiConsumer,
    UploadDataSource uploadDataSource,
    NetworkInfo networkInfo,
  ) =>
      [
        Env.baseUrl,
        Env.orderReasonsEndpoint,
        Env.goToCustomerEndpoint,
        Env.arrivedEndpoint,
        Env.noAnswerEndpoint,
        Env.refusedEndpoint,
        Env.collectPaymentEndpoint,
        Env.deliveredEndpoint,
        Env.uploadEndpoint,
      ].any((value) => value.isEmpty)
      ? FakeDeliveryDataSource(networkInfo)
      : DeliveryDataSource(apiConsumer, uploadDataSource);
}
