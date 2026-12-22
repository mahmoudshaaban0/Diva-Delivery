import 'package:diva_driver/core/formatters/phone_formatter.dart';

/// The courier-facing order status (Figma `Courier/Status Chip`).
enum OrderStatus {
  /// "مع الكابتن": assigned (API `with_courier`, earlier `new`), not
  /// started yet.
  withCourier,

  /// "في الطريق": being delivered now (API `go_to_customer`).
  onTheWay,

  /// "تم الوصول": at the customer.
  arrived,

  /// "تم التسليم".
  delivered,

  /// "لم يتم الرد": the customer didn't answer.
  noAnswer,

  /// "مرفوض": the customer refused the order (API `refused`).
  rejected;

  /// Still to deliver ("الحالية" tab); the others are "السابقة".
  bool get isCurrent => switch (this) {
    withCourier || onTheWay || arrived => true,
    delivered || noAnswer || rejected => false,
  };

  String toJson() => switch (this) {
    withCourier => 'with_courier',
    onTheWay => 'go_to_customer',
    arrived => 'arrived',
    delivered => 'delivered',
    noAnswer => 'no_answer',
    rejected => 'refused',
  };

  /// NOTE: only `with_courier` (and the older `new`), `go_to_customer`,
  /// `arrived` and `refused` are confirmed by the API so far; the other
  /// values are assumed (`on_the_way` / `rejected` are still read, e.g. from
  /// older cached lists).
  /// Unknown values fall back to [withCourier].
  static OrderStatus fromJson(String? value) => switch (value) {
    'with_courier' || 'new' => withCourier,
    'go_to_customer' || 'on_the_way' => onTheWay,
    'arrived' => arrived,
    'delivered' => delivered,
    'no_answer' => noAnswer,
    'refused' || 'rejected' => rejected,
    _ => withCourier,
  };
}

/// "أفراد (B2C)" / "شركات (B2B)". API `b2c` / `b2b`.
enum CustomerType {
  individual,
  business;

  String toJson() => this == business ? 'b2b' : 'b2c';

  static CustomerType fromJson(String? value) =>
      value == 'b2b' ? business : individual;
}

enum PaymentMethod {
  /// "الدفع عند الاستلام" (API `cod`): the courier collects the total.
  cashOnDelivery,

  /// "تحويل بنكي" (API `bank_transfer`): paid to the company, the courier
  /// never collects it.
  bankTransfer;

  String toJson() => this == bankTransfer ? 'bank_transfer' : 'cod';

  /// Missing (the list doesn't send it yet) counts as `cod`.
  static PaymentMethod fromJson(String? value) =>
      value == 'bank_transfer' ? bankTransfer : cashOnDelivery;
}

/// One order in the list (Figma `Courier/Order Card` and `Courier/Next
/// Order Card`).
///
/// `CURRENT_ORDERS_ENDPOINT` sends:
/// ```json
/// {
///   "id": 2, "number": "S101471", "date": "2026-12-08 11:14:37",
///   "status": "arrived", "customer_name": "محلات زكي للبصريات",
///   "address": "0, الشوقية , مكة المكرمة , Saudi Arabia",
///   "delivered_at": null, "closed_at": null, "total_amount": 45.52,
///   "payment": {"method": "cod", "status": "unpaid"},
///   "customer_type": "b2b", "mobile": "", "latitude": 0.0,
///   "longitude": 0.0, "items_count": 1
/// }
/// ```
/// `ORDER_DETAILS_ENDPOINT` nests the customer instead:
/// `"customer": {"name", "type", "mobile", "address", "latitude",
/// "longitude"}`. Both shapes are read here; [toJson] writes the flat one
/// (offline cache).
///
/// NOTE: not in the API yet, so they keep their defaults: `district`,
/// `city`, `distance_km`.
class OrderModel {
  const OrderModel({
    required this.id,
    required this.code,
    required this.customerName,
    required this.customerType,
    required this.phone,
    required this.district,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.assignedAt,
    required this.itemsCount,
    required this.total,
    required this.paymentMethod,
    this.address = '',
    this.distanceKm,
    this.closedAt,
    this.isPaid = false,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final customer = json['customer'] as Map<String, dynamic>? ?? const {};
    final payment = json['payment'] as Map<String, dynamic>? ?? const {};
    return OrderModel(
      id: '${json['id'] ?? ''}',
      code: json['number'] as String? ?? '',
      customerName:
          customer['name'] as String? ?? json['customer_name'] as String? ?? '',
      customerType: CustomerType.fromJson(
        customer['type'] as String? ?? json['customer_type'] as String?,
      ),
      phone: PhoneFormatter.saudiNational(
        customer['mobile'] as String? ??
            json['mobile'] as String? ??
            json['phone'] as String? ??
            '',
      ),
      district: json['district'] as String? ?? '',
      city: json['city'] as String? ?? '',
      address:
          customer['address'] as String? ?? json['address'] as String? ?? '',
      latitude:
          ((customer['latitude'] ?? json['latitude']) as num?)?.toDouble() ?? 0,
      longitude:
          ((customer['longitude'] ?? json['longitude']) as num?)?.toDouble() ??
          0,
      distanceKm: (json['distance_km'] as num?)?.toDouble(),
      status: OrderStatus.fromJson(json['status'] as String?),
      assignedAt:
          DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      closedAt: DateTime.tryParse(
        (json['delivered_at'] ?? json['closed_at']) as String? ?? '',
      ),
      itemsCount: (json['items_count'] as num?)?.toInt() ?? 0,
      total:
          (json['total_amount'] as num?)?.toDouble() ??
          (json['total'] as num?)?.toDouble() ??
          0,
      paymentMethod: PaymentMethod.fromJson(
        payment['method'] as String? ?? json['payment_method'] as String?,
      ),
      isPaid: payment['status'] == 'paid' || json['is_paid'] == true,
    );
  }

  final String id;

  /// Order number without the `#` (API `number`, e.g. `S101471`).
  final String code;
  final String customerName;
  final CustomerType customerType;

  /// Saudi national number without the country code (e.g. `501234567`).
  final String phone;

  /// e.g. "حي العليا".
  final String district;

  /// e.g. "الرياض".
  final String city;

  /// The full address on one line, as the server sends it (may hold empty
  /// `0` parts: show it through `AddressFormatter.compact`). Empty when the
  /// server sends [district] and [city] instead.
  final String address;
  final double latitude;
  final double longitude;

  /// From the courier's position; null for past orders.
  final double? distanceKm;
  final OrderStatus status;

  /// When the order was given to the courier (API `date`, current cards).
  final DateTime assignedAt;

  /// Delivered / last attempt / refused at (API `delivered_at`, else
  /// `closed_at`; past cards).
  final DateTime? closedAt;
  final int itemsCount;

  /// What the customer pays, delivery included.
  final double total;
  final PaymentMethod paymentMethod;

  /// API `payment.status == "paid"`: transfer received, or cash collected.
  final bool isPaid;

  /// The server sent the customer's coordinates (they're 0 when missing).
  bool get hasLocation => latitude != 0 || longitude != 0;

  /// Cash still to collect from the customer ("تحصيل").
  bool get needsCollection =>
      paymentMethod == PaymentMethod.cashOnDelivery && !isPaid;

  /// The same order with a new [status] (after a delivery step).
  OrderModel copyWith({OrderStatus? status}) => OrderModel(
    id: id,
    code: code,
    customerName: customerName,
    customerType: customerType,
    phone: phone,
    district: district,
    city: city,
    address: address,
    latitude: latitude,
    longitude: longitude,
    distanceKm: distanceKm,
    status: status ?? this.status,
    assignedAt: assignedAt,
    closedAt: closedAt,
    itemsCount: itemsCount,
    total: total,
    paymentMethod: paymentMethod,
    isPaid: isPaid,
  );

  /// The same shape as [OrderModel.fromJson] (used for the offline cache).
  Map<String, dynamic> toJson() => {
    'id': id,
    'number': code,
    'customer_name': customerName,
    'customer_type': customerType.toJson(),
    'phone': phone,
    'district': district,
    'city': city,
    'address': address,
    'latitude': latitude,
    'longitude': longitude,
    'distance_km': distanceKm,
    'status': status.toJson(),
    'date': assignedAt.toIso8601String(),
    'delivered_at': closedAt?.toIso8601String(),
    'items_count': itemsCount,
    'total': total,
    'payment_method': paymentMethod.toJson(),
    'is_paid': isPaid,
  };
}
