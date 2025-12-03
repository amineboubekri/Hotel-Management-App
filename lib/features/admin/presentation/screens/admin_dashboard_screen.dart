import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/admin_dashboard_providers.dart';

/// In-app admin dashboard with key KPIs and simple charts.
class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricsAsync = ref.watch(adminDashboardMetricsProvider);
    final chartAsync = ref.watch(reservationsPerDayProvider);
    final paymentsTodayAsync = ref.watch(paymentsTodayProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin dashboard'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            metricsAsync.when(
              data: (m) => paymentsTodayAsync.maybeWhen(
                data: (p) => _KpiGrid(metrics: m, paymentsToday: p),
                orElse: () => _KpiGrid(metrics: m),
              ),
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, _) => Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Failed to load metrics: $error'),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Reservations (last 7 days)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 220,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: chartAsync.when(
                    data: (data) {
                      if (data.isEmpty) {
                        return const Center(
                          child: Text('No reservations in the last 7 days.'),
                        );
                      }

                      final entries = data.entries.toList()
                        ..sort((a, b) => a.key.compareTo(b.key));

                      final spots = <FlSpot>[];
                      for (var i = 0; i < entries.length; i++) {
                        spots.add(FlSpot(i.toDouble(),
                            entries[i].value.toDouble()));
                      }

                      return LineChart(
                        LineChartData(
                          gridData: FlGridData(show: true),
                          titlesData: FlTitlesData(
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 32,
                                getTitlesWidget: (value, meta) {
                                  final index = value.toInt();
                                  if (index < 0 ||
                                      index >= entries.length) {
                                    return const SizedBox.shrink();
                                  }
                                  final date = entries[index].key;
                                  final label =
                                      '${date.month}/${date.day}';
                                  return Text(
                                    label,
                                    style: const TextStyle(fontSize: 10),
                                  );
                                },
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 28,
                              ),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          lineBarsData: [
                            LineChartBarData(
                              spots: spots,
                              isCurved: true,
                              color:
                                  Theme.of(context).colorScheme.primary,
                              barWidth: 3,
                              dotData: const FlDotData(show: true),
                            ),
                          ],
                        ),
                      );
                    },
                    loading: () => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    error: (error, _) => Center(
                      child: Text('Failed to load chart: $error'),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({
    required this.metrics,
    this.paymentsToday,
  });

  final dynamic metrics; // AdminDashboardMetrics
  final int? paymentsToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.3,
      children: [
        _KpiCard(
          title: 'Today\'s reservations',
          value: metrics.totalReservationsToday.toString(),
          icon: Icons.today,
          color: theme.colorScheme.primary,
        ),
        _KpiCard(
          title: 'This week',
          value: metrics.totalReservationsThisWeek.toString(),
          icon: Icons.date_range,
          color: theme.colorScheme.secondary,
        ),
        _KpiCard(
          title: 'This month',
          value: metrics.totalReservationsThisMonth.toString(),
          icon: Icons.calendar_month,
          color: theme.colorScheme.tertiary,
        ),
        _KpiCard(
          title: 'Revenue (month)',
          value: '\$${metrics.totalRevenueThisMonth.toStringAsFixed(0)}',
          icon: Icons.attach_money,
          color: theme.colorScheme.primaryContainer,
        ),
        _KpiCard(
          title: 'Occupancy today',
          value: '${(metrics.occupancyRateToday * 100).toStringAsFixed(0)}%',
          icon: Icons.hotel,
          color: theme.colorScheme.secondaryContainer,
        ),
        if (paymentsToday != null)
          _KpiCard(
            title: 'Payments today',
            value: paymentsToday.toString(),
            icon: Icons.payments,
            color: theme.colorScheme.primary,
          ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color),
            Text(
              title,
              style: theme.textTheme.bodySmall,
            ),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}





