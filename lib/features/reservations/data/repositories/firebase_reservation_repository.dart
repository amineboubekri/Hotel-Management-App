import '../../domain/entities/reservation.dart';
import '../../domain/repositories/reservation_repository.dart';
import '../datasources/reservations_remote_data_source.dart';

/// Firestore-backed implementation of [ReservationRepository].
class FirebaseReservationRepository implements ReservationRepository {
  FirebaseReservationRepository(this._remote);

  final ReservationsRemoteDataSource _remote;

  @override
  Stream<List<Reservation>> watchUserReservations(String userId) =>
      _remote.watchUserReservations(userId);

  @override
  Stream<List<Reservation>> watchAllReservations() =>
      _remote.watchAllReservations();

  @override
  Future<void> createReservation(Reservation reservation) =>
      _remote.createReservation(reservation);

  @override
  Future<void> updateStatus({
    required String reservationId,
    required ReservationStatus status,
  }) =>
      _remote.updateStatus(reservationId: reservationId, status: status);
}


