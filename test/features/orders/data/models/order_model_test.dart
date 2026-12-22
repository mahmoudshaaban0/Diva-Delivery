import 'package:diva_driver/features/orders/data/models/order_details_model.dart';
import 'package:diva_driver/features/orders/data/models/order_model.dart';
import 'package:diva_driver/features/orders/data/models/orders_response_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses the staging current-orders payload', () {
    final response = OrdersResponseModel.fromJson(const {
      'success': true,
      'orders': [
        {
          'id': 2,
          'number': 'S101471',
          'date': '2026-12-08 11:14:37',
          'status': 'arrived',
          'customer_name': 'محلات زكي للبصريات',
          'address': '0, الشوقية , مكة المكرمة , Saudi Arabia',
          'delivered_at': null,
          'total_amount': 45.52,
          'payment': {'method': 'cod', 'status': 'unpaid'},
          'customer_type': 'b2b',
          'mobile': '0501234567',
          'latitude': 21.4,
          'longitude': 39.8,
          'items_count': 1,
          'closed_at': null,
        },
        {
          'id': 1,
          'number': 'S101470',
          'status': 'with_courier',
          'payment': {'method': 'bank_transfer', 'status': 'paid'},
          'customer_type': 'b2c',
          'closed_at': '2026-12-08 12:00:00',
        },
      ],
    });

    final first = response.orders.first;
    expect(first.code, 'S101471');
    expect(first.status, OrderStatus.arrived);
    expect(first.total, 45.52);
    expect(first.customerType, CustomerType.business);
    expect(first.paymentMethod, PaymentMethod.cashOnDelivery);
    expect(first.needsCollection, isTrue);
    expect(first.phone, '501234567');
    expect(first.hasLocation, isTrue);
    expect(first.itemsCount, 1);

    final second = response.orders.last;
    expect(second.status, OrderStatus.withCourier);
    expect(second.customerType, CustomerType.individual);
    expect(second.needsCollection, isFalse);
    expect(second.closedAt, DateTime(2026, 12, 8, 12));
  });

  test('parses the staging order-details payload', () {
    final details = OrderDetailsModel.fromJson(const {
      'id': 2,
      'number': 'S101471',
      'date': '2026-12-08 11:14:37',
      'status': 'arrived',
      'customer': {
        'name': 'محلات زكي للبصريات',
        'type': 'b2b',
        'mobile': '',
        'address': '0, الشوقية , مكة المكرمة , Saudi Arabia',
        'national_address': '',
        'latitude': 21.4,
        'longitude': 39.8,
      },
      'products': [
        {
          'name': '[4080401/174/15] DIVA 1PC (-1.25, Amande)',
          'quantity': 1.0,
          'unit_price': 80.0,
        },
      ],
      'payment': {'method': 'cod', 'status': 'unpaid'},
      'total_amount': 45.52,
      'proofs': <dynamic>[],
      'home_photo_url': '',
      'order_photo_url': '',
    });

    expect(details.order.customerName, 'محلات زكي للبصريات');
    expect(details.order.customerType, CustomerType.business);
    expect(details.order.latitude, 21.4);
    expect(details.order.longitude, 39.8);
    expect(details.order.total, 45.52);
    expect(details.products.single.quantity, 1);
    expect(details.nationalAddress, isNull);
    // expect(details.homePhotoUrl, isNull);
    // expect(details.orderPhotoUrl, isNull);
  });

  test('cache round trip keeps the status', () {
    const order = {'id': 1, 'status': 'with_courier'};
    final parsed = OrderModel.fromJson(order);
    expect(
      OrderModel.fromJson(parsed.toJson()).status,
      OrderStatus.withCourier,
    );
  });
}
