import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/reservation.dart';

/// Data model for [Reservation] persisted in Firestore.
class ReservationModel extends Reservation {
  const ReservationModel({
    required super.id,
    required super.userId,
    required super.roomId,
    required super.checkIn,
    required super.checkOut,
    required super.guests,
    required super.totalPrice,
    required super.status,
    super.paymentIntentId,
  });

  factory ReservationModel.fromJson(Map<String, dynamic> json, String id) {
    return ReservationModel(
      id: id,
      userId: json['userId'] as String? ?? '',
      roomId: json['roomId'] as String? ?? '',
      checkIn: (json['checkIn'] as Timestamp).toDate(),
      checkOut: (json['checkOut'] as Timestamp).toDate(),
      guests: json['guests'] as int? ?? 1,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
      status:
          ReservationStatus.fromString(json['status'] as String? ?? 'pending_payment'),
      paymentIntentId: json['paymentIntentId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'userId': userId,
      'roomId': roomId,
      'checkIn': Timestamp.fromDate(checkIn),
      'checkOut': Timestamp.fromDate(checkOut),
      'guests': guests,
      'totalPrice': totalPrice,
      'status': status.asString,
      'paymentIntentId': paymentIntentId,
    };
  }
}


