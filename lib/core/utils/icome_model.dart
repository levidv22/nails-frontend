class IncomeModel {
  final double totalIncome;
  final int completedReservations;

  IncomeModel({required this.totalIncome, required this.completedReservations});

  factory IncomeModel.fromJson(Map<String, dynamic> json) {
    return IncomeModel(
      totalIncome: double.parse(json['totalIncome'].toString()),
      completedReservations: json['completedReservations'],
    );
  }
}
