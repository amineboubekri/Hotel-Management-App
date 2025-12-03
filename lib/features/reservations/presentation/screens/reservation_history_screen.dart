import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/reservation_providers.dart';
import '../../domain/entities/reservation.dart';

/// Shows reservation history for the signed-in user.
class ReservationHistoryScreen extends ConsumerWidget {
  const ReservationHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reservationsAsync = ref.watch(userReservationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My reservations'),
      ),
      body: reservationsAsync.when(
        data: (reservations) {
          if (reservations.isEmpty) {
            return const Center(
              child: Text('You have no reservations yet.'),
            );
          }

          return ListView.builder(
            itemCount: reservations.length,
            itemBuilder: (context, index) {
              final res = reservations[index];
              return _ReservationTile(reservation: res);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('Failed to load reservations: $error')),
      ),
    );
  }
}

class _ReservationTile extends StatelessWidget {
  const _ReservationTile({required this.reservation});

  final Reservation reservation;

  String _statusLabel(ReservationStatus status) {
    switch (status) {
      case ReservationStatus.pendingPayment:
        return 'Pending payment';
      case ReservationStatus.confirmed:
        return 'Confirmed';
      case ReservationStatus.cancelled:
        return 'Cancelled';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        title: Text(
          'Room ${reservation.roomId} – ${reservation.checkIn.toLocal().toString().split(' ').first}',
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nights: ${reservation.checkOut.difference(reservation.checkIn).inDays}, Guests: ${reservation.guests}',
            ),
            Text('Status: ${_statusLabel(reservation.status)}'),
          ],
        ),
        trailing: Text(
          '\$${reservation.totalPrice.toStringAsFixed(2)}',
          style: theme.textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}


