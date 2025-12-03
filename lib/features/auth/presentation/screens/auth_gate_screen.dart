import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/auth_providers.dart';
import '../../domain/value_objects/user_role.dart';

/// Listens to the authenticated user (with role) and redirects
/// to the appropriate shell:
/// - guest -> customer shell (rooms)
/// - staff -> services/restaurant staff views (later)
/// - admin -> admin dashboard
class AuthGateScreen extends ConsumerWidget {
  const AuthGateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userState = ref.watch(appUserStreamProvider);

    return userState.when(
      data: (user) {
        if (user == null) {
          // Not signed in: go to sign-in screen.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              context.goNamed('sign-in');
            }
          });
        } else {
          // Signed in: route based on role.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!context.mounted) return;

            if (user.role == UserRole.admin) {
              context.goNamed('admin-dashboard');
            } else {
              // For guest or staff we start in the customer shell for now.
              context.goNamed('rooms-overview');
            }
          });
        }

        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        body: Center(
          child: Text('Authentication error: $error'),
        ),
      ),
    );
  }
}



