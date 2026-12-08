import 'package:injectable/injectable.dart';
import 'package:limitless_code_template/core/constants/env.dart';
import 'package:limitless_code_template/core/networking/api_consumer.dart';
import 'package:limitless_code_template/core/networking/network_info.dart';
import 'package:limitless_code_template/features/delivery/data/datasources/delivery_data_source.dart';
import 'package:limitless_code_template/features/delivery/data/datasources/fake_delivery_data_source.dart';

@module
abstract class DeliveryModule {
  /// Uses the [FakeDeliveryDataSource] until `BASE_URL`,
  /// `ORDER_STATUS_ENDPOINT`, `PROOF_PHOTO_ENDPOINT` and
  /// `DELIVER_ORDER_ENDPOINT` are all configured.
  @lazySingleton
  DeliveryDataSource deliveryDataSource(
    ApiConsumer apiConsumer,
    NetworkInfo networkInfo,
  ) =>
      Env.baseUrl.isEmpty ||
          Env.orderStatusEndpoint.isEmpty ||
          Env.proofPhotoEndpoint.isEmpty ||
          Env.deliverOrderEndpoint.isEmpty
      ? FakeDeliveryDataSource(networkInfo)
      : DeliveryDataSource(apiConsumer);
}
