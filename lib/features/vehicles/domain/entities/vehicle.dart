class VehicleEntity {
  const VehicleEntity({
    this.id,
    required this.nickname,
    required this.manufacturer,
    required this.model,
    required this.registrationNumber,
    required this.purchaseDate,
    required this.odometerReading,
  });

  final int? id;
  final String nickname;
  final String manufacturer;
  final String model;
  final String registrationNumber;
  final DateTime purchaseDate;
  final int odometerReading;

  VehicleEntity copyWith({
    int? id,
    String? nickname,
    String? manufacturer,
    String? model,
    String? registrationNumber,
    DateTime? purchaseDate,
    int? odometerReading,
  }) {
    return VehicleEntity(
      id: id ?? this.id,
      nickname: nickname ?? this.nickname,
      manufacturer: manufacturer ?? this.manufacturer,
      model: model ?? this.model,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      odometerReading: odometerReading ?? this.odometerReading,
    );
  }
}
