import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/auth_providers.dart';
import '../data/datasources/services_remote_data_source.dart';
import '../data/repositories/firebase_service_repository.dart';
import '../domain/entities/service_request.dart';
import '../domain/repositories/service_repository.dart';

/// Provides the [ServiceRepository] implementation.
final serviceRepositoryProvider = Provider<ServiceRepository>((ref) {
  final remote = ServicesRemoteDataSource();
  return FirebaseServiceRepository(remote);
});

/// Watch current user's service requests.
final userServiceRequestsProvider =
    StreamProvider<List<ServiceRequest>>((ref) {
  final repo = ref.watch(serviceRepositoryProvider);
  final user = ref.watch(appUserStreamProvider).value;
  if (user == null) {
    return const Stream<List<ServiceRequest>>.empty();
  }
  return repo.watchUserRequests(user.id);
});

/// Watch all service requests (for staff/admin dashboards).
final allServiceRequestsProvider =
    StreamProvider<List<ServiceRequest>>((ref) {
  final repo = ref.watch(serviceRepositoryProvider);
  return repo.watchAllRequests();
});




