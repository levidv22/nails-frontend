class DashboardSummaryModel {
  final int activeServices;
  final int pendingReservations;
  final int totalReservations;
  final int completedReservations;
  final int totalClients;

  DashboardSummaryModel({
    required this.activeServices,
    required this.pendingReservations,
    required this.totalReservations,
    required this.completedReservations,
    required this.totalClients,
  });

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    return DashboardSummaryModel(
      activeServices: json['activeServices'],
      pendingReservations: json['pendingReservations'],
      totalReservations: json['totalReservations'],
      completedReservations: json['completedReservations'],
      totalClients: json['totalClients'],
    );
  }
}
