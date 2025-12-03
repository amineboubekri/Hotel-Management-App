import '../entities/admin_dashboard_metrics.dart';

/// Abstraction for computing admin dashboard metrics and analytics.
abstract class AdminAnalyticsRepository {
  /// Compute high-level metrics for the dashboard.
  Future<AdminDashboardMetrics> loadMetrics();

  /// Returns a map of date (yyyy-MM-dd) -> reservations count for the last N days.
  Future<Map<DateTime, int>> reservationsPerDay({int days});
}


