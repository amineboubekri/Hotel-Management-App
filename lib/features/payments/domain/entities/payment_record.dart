/// Domain entity representing a payment record stored in Firestore.
class PaymentRecord {
  const PaymentRecord({
    required this.id,
    required this.userId,
    required this.amount,
    required this.currency,
    required this.status,
    required this.timestamp,
    required this.paymentMethod,
    this.relatedReservationId,
    this.restaurantOrderId,
  });

  final String id;
  final String userId;
  final int amount; // in smallest currency unit (e.g. cents)
  final String currency;
  final String status; // success, failed, created, etc.
  final DateTime timestamp;
  final String? paymentMethod;
  final String? relatedReservationId;
  final String? restaurantOrderId;
}

/// Result of a payment attempt.
class PaymentResult {
  const PaymentResult({
    required this.success,
    required this.paymentId,
    required this.clientSecret,
    this.errorMessage,
  });

  final bool success;
  final String paymentId;
  final String clientSecret;
  final String? errorMessage;
}


