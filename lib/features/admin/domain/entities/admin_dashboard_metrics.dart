/// Aggregated metrics used on the admin dashboard.
class AdminDashboardMetrics {
  const AdminDashboardMetrics({
    required this.totalReservationsToday,
    required this.totalReservationsThisWeek,
    required this.totalReservationsThisMonth,
    required this.totalRevenueThisMonth,
    required this.occupancyRateToday,
  });

  /// Number of reservations with check-in today.
  final int totalReservationsToday;

  /// Number of reservations with check-in during the current week.
  final int totalReservationsThisWeek;

  /// Number of reservations with check-in during the current month.
  final int totalReservationsThisMonth;

  /// Sum of totalPrice for reservations in the current month.
  final double totalRevenueThisMonth;

  /// Approximate occupancy rate for today (0–1).
  final double occupancyRateToday;
}


