/// Reservation status values.
enum ReservationStatus {
  pendingPayment,
  confirmed,
  cancelled;

  String get asString {
    switch (this) {
      case ReservationStatus.pendingPayment:
        return 'pending_payment';
      case ReservationStatus.confirmed:
        return 'confirmed';
      case ReservationStatus.cancelled:
        return 'cancelled';
    }
  }

  static ReservationStatus fromString(String value) {
    switch (value) {
      case 'confirmed':
        return ReservationStatus.confirmed;
      case 'cancelled':
        return ReservationStatus.cancelled;
      case 'pending_payment':
      default:
        return ReservationStatus.pendingPayment;
    }
  }
}

/// Domain entity representing a room reservation.
class Reservation {
  const Reservation({
    required this.id,
    required this.userId,
    required this.roomId,
    required this.checkIn,
    required this.checkOut,
    required this.guests,
    required this.totalPrice,
    required this.status,
    this.paymentIntentId,
  });

  final String id;
  final String userId;
  final String roomId;
  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;
  final double totalPrice;
  final ReservationStatus status;
  final String? paymentIntentId;
}


