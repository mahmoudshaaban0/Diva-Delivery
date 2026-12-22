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

/// What a delivery proof photo shows (`proofs[].type`).
enum OrderProofType {
  /// `shipment`: the order in hand at the door.
  order,

  /// `residence`: the front of the customer's house.
  house,

  /// `branch`: the business customer's shop front.
  storefront,

  /// `invoice`: the invoice signed by the receiver.
  signedInvoice,

  /// `communication`: proof of contact with the customer.
  communication,

  /// `receipt`: the bank transfer receipt (`payment_proof.receipt`).
  transferReceipt,

  /// Any type the app doesn't know yet.
  other;

  static OrderProofType fromJson(String? value) => switch (value) {
    'shipment' => order,
    'residence' => house,
    'branch' => storefront,
    'invoice' => signedInvoice,
    'communication' => communication,
    'receipt' => transferReceipt,
    _ => other,
  };
}

/// One photo in `proofs`: `{"id": 6, "type": "shipment", "url": "…"}`.
class OrderProofModel {
  const OrderProofModel({required this.type, required this.url, this.id});

  OrderProofModel.fromJson(Map<String, dynamic> json)
    : id = (json['id'] as num?)?.toInt(),
      type = OrderProofType.fromJson(json['type'] as String?),
      url = json['url'] as String? ?? '';

  final int? id;
  final OrderProofType type;
  final String url;
}

/// Everything on "تفاصيل الطلب" (Figma Flow 03, current and past).
///
/// `ORDER_DETAILS_ENDPOINT` sends `result.order`: the `OrderModel` fields
/// (with `customer` and `payment` objects) plus
/// ```json
/// {
///   "products": [{"name": "[4080401/174/15] DIVA 1PC (-1.25, Amande)",
///                 "quantity": 1.0, "unit_price": 80.0}],
///   "customer": {..., "national_address": ""},
///   "proofs": [{"id": 6, "type": "shipment", "url": "https://…"}],
///   "payment_proof": {"collection_type": null, "collected_amount": 0.0,
///                     "receipt": null}
/// }
/// ```
/// The order's `total_amount` already includes delivery and discounts, so
/// there is no subtotal or delivery fee.
///
/// `proofs` types: `shipment`, `residence`, `branch`, `invoice`,
/// `communication`. `home_photo_url` / `order_photo_url` repeat the
/// `residence` / `shipment` photos; they are only read when `proofs` is
/// empty. `payment_proof.receipt` (shape assumed: a URL, or an object with
/// `url`) is shown as the transfer receipt photo.
///
/// NOTE: not read yet: `scheduled_date`, `warehouse`, `currency`,
/// `payment_proof.collection_type`. Not in the API: product `category` /
/// `image_url` (the package placeholder shows).
class OrderDetailsModel {
  const OrderDetailsModel({
    required this.order,
    required this.products,
    this.nationalAddress,
    this.proofs = const [],
    this.collectedAmount,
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
    final paymentProof =
        json['payment_proof'] as Map<String, dynamic>? ?? const {};
    final receipt = paymentProof['receipt'];
    final receiptUrl = receipt is Map<String, dynamic>
        ? receipt['url'] as String?
        : receipt is String
        ? receipt
        : null;
    final collectedAmount = (paymentProof['collected_amount'] as num?)
        ?.toDouble();
    final homePhotoUrl = json['home_photo_url'] as String? ?? '';
    final orderPhotoUrl = json['order_photo_url'] as String? ?? '';
    final proofs = [
      for (final item in json['proofs'] as List<dynamic>? ?? <dynamic>[])
        if (item is Map<String, dynamic>) OrderProofModel.fromJson(item),
    ].where((proof) => proof.url.isNotEmpty).toList();
    return OrderDetailsModel(
      order: OrderModel.fromJson(json),
      products: products,
      nationalAddress: nationalAddress == null || nationalAddress.isEmpty
          ? null
          : nationalAddress,
      proofs: [
        if (proofs.isNotEmpty)
          ...proofs
        else ...[
          if (orderPhotoUrl.isNotEmpty)
            OrderProofModel(type: OrderProofType.order, url: orderPhotoUrl),
          if (homePhotoUrl.isNotEmpty)
            OrderProofModel(type: OrderProofType.house, url: homePhotoUrl),
        ],
        if (receiptUrl != null && receiptUrl.isNotEmpty)
          OrderProofModel(
            type: OrderProofType.transferReceipt,
            url: receiptUrl,
          ),
      ],
      collectedAmount: collectedAmount == null || collectedAmount <= 0
          ? null
          : collectedAmount,
    );
  }

  final OrderModel order;
  final List<OrderProductModel> products;

  /// Saudi short national address (e.g. `RRRD2929`).
  final String? nationalAddress;

  /// Proof of delivery photos ("إثبات التسليم"), in the server's order.
  final List<OrderProofModel> proofs;

  /// `payment_proof.collected_amount`; null until the courier collected.
  final double? collectedAmount;

  bool get hasProofOfDelivery =>
      order.status == OrderStatus.delivered && proofs.isNotEmpty;
}
