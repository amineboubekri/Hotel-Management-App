import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/services/payment_service.dart';
import '../domain/entities/payment_record.dart';

/// Provides the shared [PaymentService] instance.
final paymentServiceProvider = Provider<PaymentService>((ref) {
  return PaymentService();
});

/// Controller to manage a single payment attempt.
class PaymentController extends AsyncNotifier<PaymentResult?> {
  @override
  Future<PaymentResult?> build() async {
    return null;
  }

  Future<void> payForReservation({
    required String reservationId,
    required int amount,
    required String currency,
  }) async {
    state = const AsyncLoading();
    final service = ref.read(paymentServiceProvider);
    state = await AsyncValue.guard(
      () => service.payForReservation(
        reservationId: reservationId,
        amount: amount,
        currency: currency,
      ),
    );
  }
}

final paymentControllerProvider =
    AsyncNotifierProvider<PaymentController, PaymentResult?>(
  PaymentController.new,
);


