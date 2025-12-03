import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/service_request.dart';

/// Data model for [ServiceRequest] persisted in Firestore.
class ServiceRequestModel extends ServiceRequest {
  const ServiceRequestModel({
    required super.id,
    required super.userId,
    required super.roomNumber,
    required super.type,
    required super.status,
    required super.createdAt,
    super.scheduledAt,
    super.notes,
  });

  factory ServiceRequestModel.fromJson(
    Map<String, dynamic> json,
    String id,
  ) {
    return ServiceRequestModel(
      id: id,
      userId: json['userId'] as String? ?? '',
      roomNumber: json['roomNumber'] as String? ?? '',
      type: ServiceType.fromString(json['type'] as String? ?? 'room_service'),
      status:
          ServiceStatus.fromString(json['status'] as String? ?? 'pending'),
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ??
          DateTime.fromMillisecondsSinceEpoch(0),
      scheduledAt: (json['scheduledAt'] as Timestamp?)?.toDate(),
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'userId': userId,
      'roomNumber': roomNumber,
      'type': type.asString,
      'status': status.asString,
      'createdAt': Timestamp.fromDate(createdAt),
      'scheduledAt':
          scheduledAt != null ? Timestamp.fromDate(scheduledAt!) : null,
      'notes': notes,
    };
  }
}




