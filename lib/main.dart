import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme.dart';
import 'data/services/auth_service.dart';
import 'data/services/location_service.dart';
import 'data/services/places_service.dart';
import 'features/location/location_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'providers/auth_provider.dart';
import 'providers/vet_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(AuthService())..init()),
        ChangeNotifierProvider(create: (_) => VetProvider(LocationService(), PlacesService())),
      ],
      child: const PetsyApp(),
    ),
  );
}

class PetsyApp extends StatelessWidget {
  const PetsyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Petsy',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.initializing) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return auth.user == null ? const OnboardingScreen() : const LocationScreen();
  }
}
