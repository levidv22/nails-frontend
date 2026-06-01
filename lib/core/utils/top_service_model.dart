class TopServiceModel {
  final int serviceId;
  final String name;
  final int totalReservations;

  TopServiceModel({
    required this.serviceId,
    required this.name,
    required this.totalReservations,
  });

  factory TopServiceModel.fromJson(Map<String, dynamic> json) {
    return TopServiceModel(
      serviceId: json['serviceId'] ?? 0,
      name: json['name'] ?? '',
      totalReservations: json['totalReservations'] ?? 0,
    );
  }
}
