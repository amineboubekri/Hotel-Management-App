import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'firebase_options.dart';

import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';

/// Entry point of the Hotel Management app.
///
/// Initializes Firebase and sets up Riverpod + GoRouter.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize Stripe
  // TODO: Replace with your actual Stripe publishable key from Stripe Dashboard
  Stripe.publishableKey = 'pk_test_YOUR_PUBLISHABLE_KEY_HERE';
  await Stripe.instance.applySettings();

  runApp(const ProviderScope(child: HotelApp()));
}

/// Root widget configuring theming and navigation.
class HotelApp extends StatelessWidget {
  const HotelApp({super.key});

  @override
  Widget build(BuildContext context) {
    final router = AppRouter.createRouter();

    return MaterialApp.router(
      title: 'Hotel Management',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
    );
  }
}

