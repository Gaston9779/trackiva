class DashboardSummary {
  const DashboardSummary({
    required this.monthKm,
    required this.monthExpenses,
    required this.estimatedTolls,
    required this.anomalies,
    required this.pendingSyncItems,
    required this.trackingStatus,
  });

  final double monthKm;
  final double monthExpenses;
  final double estimatedTolls;
  final int anomalies;
  final int pendingSyncItems;
  final String trackingStatus;
}
