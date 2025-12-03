import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../rooms/application/room_providers.dart';
import '../../../rooms/domain/entities/room.dart';
import '../../application/reservation_providers.dart';
import '../../../payments/presentation/screens/payment_review_screen.dart';

/// Screen to create a reservation for a specific room.
class ReservationFormScreen extends ConsumerStatefulWidget {
  const ReservationFormScreen({
    super.key,
    required this.roomId,
  });

  final String roomId;

  @override
  ConsumerState<ReservationFormScreen> createState() =>
      _ReservationFormScreenState();
}

class _ReservationFormScreenState
    extends ConsumerState<ReservationFormScreen> {
  DateTime? _checkIn;
  DateTime? _checkOut;
  int _guests = 1;

  bool _submitting = false;

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (range == null) return;

    setState(() {
      _checkIn = range.start;
      _checkOut = range.end;
    });
  }

  double _calculateTotal(Room room) {
    if (_checkIn == null || _checkOut == null) return 0;
    final nights = _checkOut!.difference(_checkIn!).inDays;
    if (nights <= 0) return 0;
    return room.pricePerNight * nights;
  }

  Future<void> _submit(Room room) async {
    if (_checkIn == null || _checkOut == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a date range.')),
      );
      return;
    }

    final total = _calculateTotal(room);
    if (total <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid date range selected.')),
      );
      return;
    }

    setState(() => _submitting = true);

    final controller = ref.read(reservationControllerProvider.notifier);
    final reservationId = await controller.createReservationDraft(
      roomId: room.id,
      checkIn: _checkIn!,
      checkOut: _checkOut!,
      guests: _guests,
      totalPrice: total,
    );

    if (!mounted) return;
    setState(() => _submitting = false);

    if (reservationId == null) return;

    final amountInCents = (total * 100).round();

    context.pushNamed(
      'payment-review',
      extra: PaymentReviewArgs(
        relatedId: reservationId,
        contextType: PaymentContextType.reservation,
        amount: amountInCents,
        currency: 'usd',
        description:
            'Reservation for ${room.name} from ${_checkIn!.toLocal().toString().split(' ').first} '
            'to ${_checkOut!.toLocal().toString().split(' ').first}.',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final roomAsync =
        ref.watch(roomByIdProvider(widget.roomId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reserve room'),
      ),
      body: roomAsync.when(
        data: (room) {
          if (room == null) {
            return const Center(child: Text('Room not found.'));
          }

          final total = _calculateTotal(room);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  room.name,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  '\$${room.pricePerNight.toStringAsFixed(0)}/night',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Stay dates'),
                  subtitle: Text(
                    _checkIn != null && _checkOut != null
                        ? '${_checkIn!.toLocal().toString().split(' ').first} → ${_checkOut!.toLocal().toString().split(' ').first}'
                        : 'Choose check-in and check-out dates',
                  ),
                  trailing: TextButton(
                    onPressed: _pickDateRange,
                    child: const Text('Select dates'),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Guests'),
                    DropdownButton<int>(
                      value: _guests,
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => _guests = value);
                      },
                      items: List<int>.generate(
                        room.capacity,
                        (index) => index + 1,
                      )
                          .map(
                            (value) => DropdownMenuItem<int>(
                              value: value,
                              child: Text('$value'),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Payment summary'),
                        const SizedBox(height: 8),
                        Text(
                          total > 0
                              ? 'Total: \$${total.toStringAsFixed(2)}'
                              : 'Select dates to see total price',
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Payment will be processed securely via Stripe in test mode.',
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _submitting ? null : () => _submit(room),
                  child: _submitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Confirm & pay (test)'),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('Failed to load room: $error')),
      ),
    );
  }
}


