import 'package:limitless_code_template/core/constants/env.dart';
import 'package:limitless_code_template/core/error/exceptions.dart';
import 'package:limitless_code_template/core/networking/api_consumer.dart';
import 'package:limitless_code_template/features/orders/data/models/order_details_model.dart';
import 'package:limitless_code_template/features/orders/data/models/orders_response_model.dart';

/// Courier orders API (Odoo JSON-RPC, bearer token). Endpoints come from
/// `env/<flavor>.json`.
class OrdersDataSource {
  OrdersDataSource(this.apiConsumer);
  final ApiConsumer apiConsumer;

  /// `{"params": {}}` → `{"result": {"success": true, "orders": [...]}}`.
  ///
  /// Current orders: `CURRENT_ORDERS_ENDPOINT`. Previous orders:
  /// `PREVIOUS_ORDERS_ENDPOINT` (NOTE: contract not shared yet, assumed to
  /// answer like the current list). While it is empty the previous list is
  /// empty, without a request.
  Future<OrdersResponseModel> getOrders(OrdersScope scope) async {
    final endpoint = switch (scope) {
      OrdersScope.current => Env.currentOrdersEndpoint,
      OrdersScope.previous => Env.previousOrdersEndpoint,
    };
    if (endpoint.isEmpty) return const OrdersResponseModel(orders: []);
    final response = await apiConsumer.post(
      endpoint,
      body: {'params': <String, dynamic>{}},
    );
    final json = response as Map<String, dynamic>? ?? {};
    final result = json['result'] as Map<String, dynamic>? ?? {};
    if (result['success'] != true) {
      throw BadRequestException(result['error'] as String?);
    }
    return OrdersResponseModel.fromJson(result);
  }

  /// `{"params": {"order_id": 2}}` → `{"result": {"success": true,
  /// "order": {...}}}`. While `ORDER_DETAILS_ENDPOINT` is empty, this fails
  /// with [NotFoundException].
  ///
  /// NOTE: the param name `order_id` is assumed (not in the shared sample).
  Future<OrderDetailsModel> getOrderDetails(String id) async {
    if (Env.orderDetailsEndpoint.isEmpty) throw const NotFoundException();
    final response = await apiConsumer.post(
      Env.orderDetailsEndpoint,
      body: {
        'params': {'order_id': int.tryParse(id) ?? id},
      },
    );
    final json = response as Map<String, dynamic>? ?? {};
    final result = json['result'] as Map<String, dynamic>? ?? {};
    if (result['success'] != true) {
      throw BadRequestException(result['error'] as String?);
    }
    return OrderDetailsModel.fromJson(
      result['order'] as Map<String, dynamic>? ?? {},
    );
  }
}
