import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/reservation.dart';
import '../models/reservation_model.dart';

/// Firestore access for reservations.
class ReservationsRemoteDataSource {
  ReservationsRemoteDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('reservations');

  Stream<List<Reservation>> watchUserReservations(String userId) {
    return _collection
        .where('userId', isEqualTo: userId)
        .orderBy('checkIn', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ReservationModel.fromJson(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<Reservation>> watchAllReservations() {
    return _collection
        .orderBy('checkIn', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ReservationModel.fromJson(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> createReservation(Reservation reservation) {
    final model = ReservationModel(
      id: reservation.id,
      userId: reservation.userId,
      roomId: reservation.roomId,
      checkIn: reservation.checkIn,
      checkOut: reservation.checkOut,
      guests: reservation.guests,
      totalPrice: reservation.totalPrice,
      status: reservation.status,
      paymentIntentId: reservation.paymentIntentId,
    );

    return _collection.doc(reservation.id).set(model.toJson());
  }

  Future<void> updateStatus({
    required String reservationId,
    required ReservationStatus status,
  }) {
    return _collection.doc(reservationId).update(
      <String, dynamic>{'status': status.asString},
    );
  }
}


