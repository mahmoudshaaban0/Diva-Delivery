import 'package:diva_driver/features/orders/data/models/order_model.dart';

/// One product line (Figma `Courier/Product Row`).
class OrderProductModel {
  const OrderProductModel({
    required this.name,
    required this.category,
    required this.quantity,
    required this.unitPrice,
    this.imageUrl,
  });

  OrderProductModel.fromJson(Map<String, dynamic> json)
    : name = json['name'] as String? ?? '',
      category = json['category'] as String? ?? '',
      quantity = (json['quantity'] as num?)?.toInt() ?? 0,
      unitPrice = (json['unit_price'] as num?)?.toDouble() ?? 0,
      imageUrl = json['image_url'] as String?;

  final String name;

  /// e.g. "مشروبات". Empty when the server doesn't send one.
  final String category;
  final int quantity;
  final double unitPrice;

  /// Product photo; the package icon is shown when null.
  final String? imageUrl;

  double get total => unitPrice * quantity;
}

/// Everything on "تفاصيل الطلب" (Figma Flow 03, current and past).
///
/// `ORDER_DETAILS_ENDPOINT` sends `result.order`: the `OrderModel` fields
/// (with `customer` and `payment` objects) plus
/// ```json
/// {
///   "products": [{"name": "[4080401/174/15] DIVA 1PC (-1.25, Amande)",
///                 "quantity": 1.0, "unit_price": 80.0}],
///   "customer": {..., "national_address": ""}
/// }
/// ```
/// The order's `total_amount` already includes delivery and discounts, so
/// there is no subtotal or delivery fee.
///
/// `home_photo_url` / `order_photo_url` come as `""` until there's a photo
/// (read as null).
///
/// NOTE: not read yet: `proofs` (always `[]` so far, shape unknown),
/// `payment_proof`, `scheduled_date`, `warehouse`, `currency`. Not in the
/// API: product `category` / `image_url` (the package placeholder shows).
class OrderDetailsModel {
  const OrderDetailsModel({
    required this.order,
    required this.products,
    this.nationalAddress,
    this.homePhotoUrl,
    this.orderPhotoUrl,
  });

  factory OrderDetailsModel.fromJson(Map<String, dynamic> json) {
    final customer = json['customer'] as Map<String, dynamic>? ?? const {};
    final products = [
      for (final item in json['products'] as List<dynamic>? ?? <dynamic>[])
        OrderProductModel.fromJson(item as Map<String, dynamic>),
    ];
    final nationalAddress =
        customer['national_address'] as String? ??
        json['national_address'] as String?;
    final homePhotoUrl = json['home_photo_url'] as String?;
    final orderPhotoUrl = json['order_photo_url'] as String?;
    return OrderDetailsModel(
      order: OrderModel.fromJson(json),
      products: products,
      nationalAddress: nationalAddress == null || nationalAddress.isEmpty
          ? null
          : nationalAddress,
      homePhotoUrl: homePhotoUrl == null || homePhotoUrl.isEmpty
          ? null
          : homePhotoUrl,
      orderPhotoUrl: orderPhotoUrl == null || orderPhotoUrl.isEmpty
          ? null
          : orderPhotoUrl,
    );
  }

  final OrderModel order;
  final List<OrderProductModel> products;

  /// Saudi short national address (e.g. `RRRD2929`).
  final String? nationalAddress;

  /// Proof of delivery ("إثبات التسليم"), past delivered orders only.
  final String? homePhotoUrl;
  final String? orderPhotoUrl;

  bool get hasProofOfDelivery => order.status == OrderStatus.delivered;
}
