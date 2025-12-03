import '../../domain/entities/app_user.dart';
import '../../domain/value_objects/user_role.dart';

/// Data model for [AppUser] persisted in Firestore.
class AppUserModel extends AppUser {
  const AppUserModel({
    required super.id,
    required super.email,
    required super.displayName,
    required super.role,
  });

  factory AppUserModel.fromJson(
    Map<String, dynamic> json,
    String id,
  ) {
    return AppUserModel(
      id: id,
      email: json['email'] as String? ?? '',
      displayName: json['displayName'] as String?,
      role: UserRole.fromString(json['role'] as String? ?? 'guest'),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'email': email,
      'displayName': displayName,
      'role': role.asString,
    };
  }
}




