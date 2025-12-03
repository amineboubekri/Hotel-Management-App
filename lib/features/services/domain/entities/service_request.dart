/// Types of hotel services that can be requested.
enum ServiceType {
  spa,
  laundry,
  taxi,
  roomService;

  String get asString {
    switch (this) {
      case ServiceType.spa:
        return 'spa';
      case ServiceType.laundry:
        return 'laundry';
      case ServiceType.taxi:
        return 'taxi';
      case ServiceType.roomService:
        return 'room_service';
    }
  }

  static ServiceType fromString(String value) {
    switch (value) {
      case 'spa':
        return ServiceType.spa;
      case 'laundry':
        return ServiceType.laundry;
      case 'taxi':
        return ServiceType.taxi;
      case 'room_service':
        return ServiceType.roomService;
      default:
        return ServiceType.roomService;
    }
  }
}

/// Status of a service request.
enum ServiceStatus {
  pending,
  inProgress,
  completed,
  cancelled;

  String get asString {
    switch (this) {
      case ServiceStatus.pending:
        return 'pending';
      case ServiceStatus.inProgress:
        return 'in_progress';
      case ServiceStatus.completed:
        return 'completed';
      case ServiceStatus.cancelled:
        return 'cancelled';
    }
  }

  static ServiceStatus fromString(String value) {
    switch (value) {
      case 'in_progress':
        return ServiceStatus.inProgress;
      case 'completed':
        return ServiceStatus.completed;
      case 'cancelled':
        return ServiceStatus.cancelled;
      case 'pending':
      default:
        return ServiceStatus.pending;
    }
  }
}

/// Domain entity representing a generic hotel service request.
class ServiceRequest {
  const ServiceRequest({
    required this.id,
    required this.userId,
    required this.roomNumber,
    required this.type,
    required this.status,
    required this.createdAt,
    this.scheduledAt,
    this.notes,
  });

  final String id;
  final String userId;
  final String roomNumber;
  final ServiceType type;
  final ServiceStatus status;
  final DateTime createdAt;
  final DateTime? scheduledAt;
  final String? notes;
}




