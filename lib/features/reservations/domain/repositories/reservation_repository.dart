import '../entities/reservation.dart';

/// Abstraction for reservations (user + admin views).
abstract class ReservationRepository {
  Stream<List<Reservation>> watchUserReservations(String userId);

  Stream<List<Reservation>> watchAllReservations();

  Future<void> createReservation(Reservation reservation);

  Future<void> updateStatus({
    required String reservationId,
    required ReservationStatus status,
  });
}


