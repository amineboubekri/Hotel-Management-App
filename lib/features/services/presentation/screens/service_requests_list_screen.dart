import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/service_providers.dart';
import '../../domain/entities/service_request.dart';

/// Staff/admin view listing all service requests.
class ServiceRequestsListScreen extends ConsumerWidget {
  const ServiceRequestsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(allServiceRequestsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Service Requests'),
      ),
      body: requestsAsync.when(
        data: (requests) {
          if (requests.isEmpty) {
            return const Center(child: Text('No service requests yet.'));
          }

          return ListView.builder(
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final req = requests[index];
              return _RequestTile(request: req);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Text('Failed to load requests: $error'),
        ),
      ),
    );
  }
}

class _RequestTile extends StatelessWidget {
  const _RequestTile({required this.request});

  final ServiceRequest request;

  String _typeLabel(ServiceType type) {
    switch (type) {
      case ServiceType.spa:
        return 'Spa';
      case ServiceType.laundry:
        return 'Laundry';
      case ServiceType.taxi:
        return 'Taxi';
      case ServiceType.roomService:
        return 'Room Service';
    }
  }

  String _statusLabel(ServiceStatus status) {
    switch (status) {
      case ServiceStatus.pending:
        return 'Pending';
      case ServiceStatus.inProgress:
        return 'In progress';
      case ServiceStatus.completed:
        return 'Completed';
      case ServiceStatus.cancelled:
        return 'Cancelled';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        title: Text('${_typeLabel(request.type)} – Room ${request.roomNumber}'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Status: ${_statusLabel(request.status)}'),
            if (request.notes != null && request.notes!.isNotEmpty)
              Text('Notes: ${request.notes}'),
          ],
        ),
        trailing: Text(
          request.createdAt.toLocal().toString().split('.').first,
          style: theme.textTheme.bodySmall,
        ),
      ),
    );
  }
}




