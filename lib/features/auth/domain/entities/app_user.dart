import '../value_objects/user_role.dart';

/// Domain entity representing an authenticated user in the hotel system.
class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    required this.displayName,
    required this.role,
  });

  final String id;
  final String email;
  final String? displayName;
  final UserRole role;
}




