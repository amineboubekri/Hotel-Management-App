import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/auth_gate_screen.dart';
import '../../features/auth/presentation/screens/sign_in_screen.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/rooms/presentation/screens/rooms_overview_screen.dart';
import '../../features/restaurant/presentation/screens/restaurant_overview_screen.dart';
import '../../features/services/presentation/screens/services_overview_screen.dart';
import '../../features/services/presentation/screens/service_request_form_screen.dart';
import '../../features/services/presentation/screens/service_requests_list_screen.dart';
import '../../features/services/domain/entities/service_request.dart';
import '../../features/reservations/presentation/screens/reservation_form_screen.dart';
import '../../features/reservations/presentation/screens/reservation_history_screen.dart';
import '../../features/payments/presentation/screens/payment_review_screen.dart';
import '../../features/payments/presentation/screens/payment_result_screen.dart';

/// Defines all top-level routes and role-based shell navigation.
///
/// At this stage, only minimal placeholder screens are wired;
/// feature-specific navigation will be expanded in their respective modules.
class AppRouter {
  AppRouter._();

  static final rootNavigatorKey = GlobalKey<NavigatorState>();

  static GoRouter createRouter() {
    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: '/',
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          name: 'auth-gate',
          builder: (context, state) => const AuthGateScreen(),
        ),
        GoRoute(
          path: '/sign-in',
          name: 'sign-in',
          builder: (context, state) => const SignInScreen(),
        ),
        // Guest / customer shell (rooms, restaurant, services, account etc.)
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return Scaffold(
              body: navigationShell,
              bottomNavigationBar: NavigationBar(
                selectedIndex: navigationShell.currentIndex,
                onDestinationSelected: navigationShell.goBranch,
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.bed_outlined),
                    selectedIcon: Icon(Icons.bed),
                    label: 'Rooms',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.restaurant_menu_outlined),
                    selectedIcon: Icon(Icons.restaurant),
                    label: 'Restaurant',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.room_service_outlined),
                    selectedIcon: Icon(Icons.room_service),
                    label: 'Services',
                  ),
                ],
              ),
            );
          },
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/rooms',
                  name: 'rooms-overview',
                  builder: (context, state) => const RoomsOverviewScreen(),
                  routes: [
                    GoRoute(
                      path: 'reserve/:roomId',
                      name: 'reservation-form',
                      builder: (context, state) {
                        final roomId =
                            state.pathParameters['roomId'] ?? '';
                        return ReservationFormScreen(roomId: roomId);
                      },
                    ),
                    GoRoute(
                      path: 'history',
                      name: 'reservation-history',
                      builder: (context, state) =>
                          const ReservationHistoryScreen(),
                    ),
                    GoRoute(
                      path: 'payment-review',
                      name: 'payment-review',
                      builder: (context, state) {
                        final args = state.extra as PaymentReviewArgs;
                        return PaymentReviewScreen(args: args);
                      },
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/restaurant',
                  name: 'restaurant-overview',
                  builder: (context, state) =>
                      const RestaurantOverviewScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/services',
                  name: 'services-overview',
                  builder: (context, state) => const ServicesOverviewScreen(),
                ),
                GoRoute(
                  path: '/services/request/:type',
                  name: 'service-request-form',
                  builder: (context, state) {
                    final typeParam = state.pathParameters['type'] ?? 'room_service';
                    final type = ServiceType.fromString(typeParam);
                    return ServiceRequestFormScreen(type: type);
                  },
                ),
              ],
            ),
          ],
        ),
        // Admin dashboard root.
        GoRoute(
          path: '/admin',
          name: 'admin-dashboard',
          builder: (context, state) => const AdminDashboardScreen(),
          routes: [
            GoRoute(
              path: 'service-requests',
              name: 'admin-service-requests',
              builder: (context, state) =>
                  const ServiceRequestsListScreen(),
            ),
          ],
        ),
        GoRoute(
          path: '/payment-success',
          name: 'payment-success',
          builder: (context, state) => const PaymentSuccessScreen(),
        ),
      ],
    );
  }
}


