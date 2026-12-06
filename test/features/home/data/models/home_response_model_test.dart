import 'package:flutter_test/flutter_test.dart';
import 'package:limitless_code_template/features/home/data/models/home_response_model.dart';

void main() {
  test('parses the staging home payload', () {
    final home = HomeResponseModel.fromJson(const {
      'success': true,
      'courier': {'name': 'waqas', 'city': ''},
      'total_orders': 7,
      'total_collected': 120.5,
      'new_orders': 3,
      'completed_orders': 3,
      'canceled_orders': 1,
    });

    expect(home.courierName, 'waqas');
    expect(home.area, isEmpty);
    expect(home.totalOrders, 7);
    expect(home.totalCollected, 120.5);
    expect(home.pendingOrders, 3);
    expect(home.completedOrders, 3);
    expect(home.cancelledOrders, 1);
    expect(home.warehouse, isNull);
    expect(home.isDayStarted, isFalse);
    expect(home.announcements, isEmpty);
  });
}
