class VehicleModel {
  const VehicleModel({
    required this.id,
    required this.number,
    this.driverName,
    this.isActive = true,
  });

  final String id;
  final String number;
  final String? driverName;
  final bool isActive;

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      id: json['id']?.toString() ?? '',
      number: json['number'] as String? ?? json['vehicle_number'] as String? ?? '',
      driverName: json['driver_name'] as String?,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'number': number,
        'driver_name': driverName,
        'is_active': isActive,
      };
}
