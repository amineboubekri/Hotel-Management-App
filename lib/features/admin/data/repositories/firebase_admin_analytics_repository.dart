import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/admin_dashboard_metrics.dart';
import '../../domain/repositories/admin_analytics_repository.dart';

/// Firestore-backed implementation for admin analytics.
class FirebaseAdminAnalyticsRepository implements AdminAnalyticsRepository {
  FirebaseAdminAnalyticsRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _reservations =>
      _firestore.collection('reservations');

  CollectionReference<Map<String, dynamic>> get _rooms =>
      _firestore.collection('rooms');

  @override
  Future<AdminDashboardMetrics> loadMetrics() async {
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final startOfWeek =
        startOfToday.subtract(Duration(days: startOfToday.weekday - 1));
    final startOfMonth = DateTime(now.year, now.month);

    // Reservations today.
    final todaySnap = await _reservations
        .where('checkIn', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfToday))
        .where('checkIn', isLessThan: Timestamp.fromDate(startOfToday.add(const Duration(days: 1))))
        .get();

    // Reservations this week.
    final weekSnap = await _reservations
        .where('checkIn', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfWeek))
        .where('checkIn', isLessThan: Timestamp.fromDate(startOfWeek.add(const Duration(days: 7))))
        .get();

    // Reservations this month.
    final monthSnap = await _reservations
        .where('checkIn', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
        .where('checkIn', isLessThan: Timestamp.fromDate(
          DateTime(now.year, now.month + 1),
        ))
        .get();

    double revenue = 0;
    for (final doc in monthSnap.docs) {
      final data = doc.data();
      final price = (data['totalPrice'] as num?)?.toDouble() ?? 0;
      revenue += price;
    }

    // Approximate occupancy: number of reservations overlapping today / room count.
    final roomsSnap = await _rooms.get();
    final roomCount = roomsSnap.size == 0 ? 1 : roomsSnap.size;

    final occupancySnap = await _reservations
        .where('checkIn', isLessThanOrEqualTo: Timestamp.fromDate(startOfToday))
        .where('checkOut', isGreaterThan: Timestamp.fromDate(startOfToday))
        .get();

    final occupancyRate = (occupancySnap.size / roomCount).clamp(0, 1).toDouble();

    return AdminDashboardMetrics(
      totalReservationsToday: todaySnap.size,
      totalReservationsThisWeek: weekSnap.size,
      totalReservationsThisMonth: monthSnap.size,
      totalRevenueThisMonth: revenue,
      occupancyRateToday: occupancyRate,
    );
  }

  @override
  Future<Map<DateTime, int>> reservationsPerDay({int days = 7}) async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: days - 1));

    final snap = await _reservations
        .where('checkIn', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('checkIn', isLessThan: Timestamp.fromDate(
          DateTime(now.year, now.month, now.day + 1),
        ))
        .get();

    final Map<String, int> countsByDay = {};
    final formatter = DateFormat('yyyy-MM-dd');

    for (final doc in snap.docs) {
      final ts = doc.data()['checkIn'] as Timestamp;
      final date = DateTime(ts.toDate().year, ts.toDate().month, ts.toDate().day);
      final key = formatter.format(date);
      countsByDay[key] = (countsByDay[key] ?? 0) + 1;
    }

    // Build a dense map with zero values for missing days.
    final Map<DateTime, int> result = {};
    for (int i = 0; i < days; i++) {
      final date = DateTime(start.year, start.month, start.day + i);
      final key = formatter.format(date);
      result[date] = countsByDay[key] ?? 0;
    }

    return result;
  }
}


