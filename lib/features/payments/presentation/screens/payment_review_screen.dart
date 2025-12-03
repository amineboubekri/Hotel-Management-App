import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/payment_providers.dart';

/// Context of the payment, used for routing and analytics.
enum PaymentContextType { reservation, restaurant }

class PaymentReviewArgs {
  const PaymentReviewArgs({
    required this.relatedId,
    required this.contextType,
    required this.amount,
    required this.currency,
    this.description,
  });

  final String relatedId;
  final PaymentContextType contextType;
  final int amount; // in smallest currency unit
  final String currency;
  final String? description;
}

/// Review screen shown before opening the Stripe payment UI.
class PaymentReviewScreen extends ConsumerWidget {
  const PaymentReviewScreen({
    super.key,
    required this.args,
  });

  final PaymentReviewArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentState = ref.watch(paymentControllerProvider);
    final isLoading = paymentState.isLoading;

    final amountFormatted =
        (args.amount / 100).toStringAsFixed(2); // assume cents

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment review'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              args.contextType == PaymentContextType.reservation
                  ? 'Room reservation payment'
                  : 'Restaurant order payment',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              args.description ?? '',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Amount to pay'),
                    const SizedBox(height: 8),
                    Text(
                      '$amountFormatted ${args.currency.toUpperCase()}',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Your card will be charged using Stripe in test mode.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            if (paymentState.hasError)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  paymentState.error.toString(),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      final controller =
                          ref.read(paymentControllerProvider.notifier);
                      if (args.contextType == PaymentContextType.reservation) {
                        await controller.payForReservation(
                          reservationId: args.relatedId,
                          amount: args.amount,
                          currency: args.currency,
                        );
                      } else {
                        // TODO: implement restaurant payments similarly.
                      }

                      final result =
                          ref.read(paymentControllerProvider).valueOrNull;
                      if (result == null) return;

                      if (result.success) {
                        if (!context.mounted) return;
                        context.goNamed('payment-success');
                      }
                    },
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Pay with card'),
            ),
          ],
        ),
      ),
    );
  }
}


