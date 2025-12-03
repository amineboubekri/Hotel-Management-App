import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/service_request.dart';
import '../models/service_request_model.dart';

/// Firestore access for hotel service requests.
class ServicesRemoteDataSource {
  ServicesRemoteDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('service_requests');

  Stream<List<ServiceRequest>> watchUserRequests(String userId) {
    return _collection
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ServiceRequestModel.fromJson(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<ServiceRequest>> watchAllRequests() {
    return _collection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ServiceRequestModel.fromJson(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> createRequest(ServiceRequest request) {
    final model = ServiceRequestModel(
      id: request.id,
      userId: request.userId,
      roomNumber: request.roomNumber,
      type: request.type,
      status: request.status,
      createdAt: request.createdAt,
      scheduledAt: request.scheduledAt,
      notes: request.notes,
    );

    return _collection.doc(request.id).set(model.toJson());
  }

  Future<void> updateStatus({
    required String requestId,
    required ServiceStatus status,
  }) {
    return _collection.doc(requestId).update(
      <String, dynamic>{'status': status.asString},
    );
  }
}




