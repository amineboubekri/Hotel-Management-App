/// Represents a role in the hotel system.
///
/// Used for role-based navigation and authorization in the app.
enum UserRole {
  guest,
  staff,
  admin;

  static UserRole fromString(String role) {
    switch (role) {
      case 'staff':
        return UserRole.staff;
      case 'admin':
        return UserRole.admin;
      case 'guest':
      default:
        return UserRole.guest;
    }
  }

  String get asString {
    switch (this) {
      case UserRole.staff:
        return 'staff';
      case UserRole.admin:
        return 'admin';
      case UserRole.guest:
        return 'guest';
    }
  }
}




