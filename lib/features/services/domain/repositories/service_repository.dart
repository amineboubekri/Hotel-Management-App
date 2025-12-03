import '../entities/service_request.dart';

/// Abstraction for hotel service requests (spa, laundry, taxi, room service).
abstract class ServiceRepository {
  /// Stream all requests for the current user.
  Stream<List<ServiceRequest>> watchUserRequests(String userId);

  /// Stream all requests (for staff/admin dashboards).
  Stream<List<ServiceRequest>> watchAllRequests();

  Future<void> createRequest(ServiceRequest request);

  Future<void> updateStatus({
    required String requestId,
    required ServiceStatus status,
  });
}




