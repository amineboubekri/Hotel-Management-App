import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/repositories/firebase_admin_analytics_repository.dart';
import '../domain/entities/admin_dashboard_metrics.dart';
import '../domain/repositories/admin_analytics_repository.dart';

/// Provides the [AdminAnalyticsRepository] implementation.
final adminAnalyticsRepositoryProvider =
    Provider<AdminAnalyticsRepository>((ref) {
  return FirebaseAdminAnalyticsRepository();
});

/// Loads high-level admin dashboard metrics.
final adminDashboardMetricsProvider =
    FutureProvider<AdminDashboardMetrics>((ref) {
  final repo = ref.watch(adminAnalyticsRepositoryProvider);
  return repo.loadMetrics();
});

/// Reservations per day for the last 7 days.
final reservationsPerDayProvider =
    FutureProvider<Map<DateTime, int>>((ref) {
  final repo = ref.watch(adminAnalyticsRepositoryProvider);
  return repo.reservationsPerDay(days: 7);
});

/// Total payments today for admin KPI and a basic revenue chart source.
final paymentsTodayProvider = FutureProvider<int>((ref) async {
  final firestore = FirebaseFirestore.instance;
  final now = DateTime.now();
  final startOfToday = DateTime(now.year, now.month, now.day);

  final snap = await firestore
      .collection('payments')
      .where('timestamp',
          isGreaterThanOrEqualTo: Timestamp.fromDate(startOfToday))
      .where(
        'timestamp',
        isLessThan: Timestamp.fromDate(
          startOfToday.add(const Duration(days: 1)),
        ),
      )
      .where('status', isEqualTo: 'success')
      .get();

  return snap.size;
});


