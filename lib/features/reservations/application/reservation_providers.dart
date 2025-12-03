import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../auth/application/auth_providers.dart';
import '../data/datasources/reservations_remote_data_source.dart';
import '../data/repositories/firebase_reservation_repository.dart';
import '../domain/entities/reservation.dart';
import '../domain/repositories/reservation_repository.dart';

/// Provides the [ReservationRepository] implementation.
final reservationRepositoryProvider = Provider<ReservationRepository>((ref) {
  final remote = ReservationsRemoteDataSource();
  return FirebaseReservationRepository(remote);
});

/// Watch current user's reservations.
final userReservationsProvider =
    StreamProvider<List<Reservation>>((ref) {
  final repo = ref.watch(reservationRepositoryProvider);
  final user = ref.watch(appUserStreamProvider).value;
  if (user == null) {
    return const Stream<List<Reservation>>.empty();
  }
  return repo.watchUserReservations(user.id);
});

/// Simple controller for creating reservations.
class ReservationController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {
    // no-op; we only care about mutation states.
  }

  Future<String?> createReservationDraft({
    required String roomId,
    required DateTime checkIn,
    required DateTime checkOut,
    required int guests,
    required double totalPrice,
  }) async {
    final repo = ref.read(reservationRepositoryProvider);
    final user = ref.read(appUserStreamProvider).value;
    if (user == null) {
      throw Exception('User must be signed in to create a reservation');
    }

    final id = const Uuid().v4();
    final reservation = Reservation(
      id: id,
      userId: user.id,
      roomId: roomId,
      checkIn: checkIn,
      checkOut: checkOut,
      guests: guests,
      totalPrice: totalPrice,
      status: ReservationStatus.pendingPayment,
      paymentIntentId: null,
    );

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => repo.createReservation(reservation),
    );
    return id;
  }
}

final reservationControllerProvider =
    AsyncNotifierProvider<ReservationController, void>(
        ReservationController.new);


