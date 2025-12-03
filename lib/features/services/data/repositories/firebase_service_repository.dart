import '../../domain/entities/service_request.dart';
import '../../domain/repositories/service_repository.dart';
import '../datasources/services_remote_data_source.dart';

/// Firestore-backed implementation of [ServiceRepository].
class FirebaseServiceRepository implements ServiceRepository {
  FirebaseServiceRepository(this._remote);

  final ServicesRemoteDataSource _remote;

  @override
  Stream<List<ServiceRequest>> watchUserRequests(String userId) =>
      _remote.watchUserRequests(userId);

  @override
  Stream<List<ServiceRequest>> watchAllRequests() =>
      _remote.watchAllRequests();

  @override
  Future<void> createRequest(ServiceRequest request) =>
      _remote.createRequest(request);

  @override
  Future<void> updateStatus({
    required String requestId,
    required ServiceStatus status,
  }) =>
      _remote.updateStatus(requestId: requestId, status: status);
}




