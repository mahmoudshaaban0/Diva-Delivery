import 'package:flutter_test/flutter_test.dart';
import 'package:limitless_code_template/features/profile/data/models/profile_response_model.dart';

void main() {
  test('parses the staging profile payload', () {
    final profile = ProfileResponseModel.fromJson(const {
      'name': 'waqas',
      'email': 'waqas@expertspartners.com',
      'phone': '+966 58 329 4311',
      'city': '',
      'country': '',
      'photo_url':
          'https://example.odoo.com/web/image/res.partner/21763/image_128',
      'lang': 'en_US',
      'warehouse': null,
      'supervisor': null,
      'vehicles': [
        {
          'id': 2,
          'name': 'test vehicle',
          'vehicle_number': '1212',
          'vehicle_type': 'car',
        },
      ],
    });

    expect(profile.name, 'waqas');
    expect(profile.phone, '583294311');
    expect(profile.photoUrl, startsWith('https://'));
    expect(profile.lang, 'en_US');
    expect(profile.warehouse, isEmpty);
    expect(profile.supervisor, isEmpty);
    expect(profile.code, isEmpty);
    expect(profile.isOnDuty, isNull);
    expect(profile.vehicles.single.number, '1212');
    expect(profile.vehicle, 'test vehicle · 1212');
  });

  test('reads warehouse given as an object and photo_url false', () {
    final profile = ProfileResponseModel.fromJson(const {
      'warehouse': {'id': 1, 'name': 'Riyadh'},
      'supervisor': 'Khalid',
      'photo_url': false,
    });

    expect(profile.warehouse, 'Riyadh');
    expect(profile.supervisor, 'Khalid');
    expect(profile.photoUrl, isNull);
  });
}
