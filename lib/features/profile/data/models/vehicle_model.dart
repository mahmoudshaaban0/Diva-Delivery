/// A vehicle assigned to the courier (`profile.vehicles[]`):
/// `{"id": 2, "name": "test vehicle", "vehicle_number": "1212",
/// "vehicle_type": "car"}`.
class VehicleModel {
  const VehicleModel({
    required this.id,
    required this.name,
    required this.number,
    required this.type,
  });

  VehicleModel.fromJson(Map<String, dynamic> json)
    : id = (json['id'] as num?)?.toInt() ?? 0,
      name = json['name'] as String? ?? '',
      number = json['vehicle_number'] as String? ?? '',
      type = json['vehicle_type'] as String? ?? '';

  final int id;
  final String name;

  /// Plate number.
  final String number;

  /// e.g. `car`.
  final String type;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'vehicle_number': number,
    'vehicle_type': type,
  };
}
