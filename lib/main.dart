import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/l10n/app_strings.dart';
import 'core/router/app_routes.dart';
import 'core/theme.dart';
import 'data/repositories/booking_repository.dart';
import 'data/repositories/groomer_repository.dart';
import 'data/repositories/pet_repository.dart';
import 'data/repositories/sitter_repository.dart';
import 'data/repositories/vet_repository.dart';
import 'data/services/location_service.dart';
import 'features/home/home_shell.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'providers/booking_provider.dart';
import 'providers/home_tab_provider.dart';
import 'providers/pet_provider.dart';
import 'providers/services_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HomeTabProvider()),
        ChangeNotifierProvider(
          create: (_) => PetProvider(LocalPetRepository())..init(),
        ),
        ChangeNotifierProvider(
          create: (_) => ServicesProvider(
            MockVetRepository(),
            MockGroomerRepository(),
            MockSitterRepository(),
            LocationService(),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => BookingProvider(LocalBookingRepository())..init(),
        ),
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
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      onGenerateRoute: AppRoutes.onGenerateRoute,
      home: const AppEntryGate(),
    );
  }
}

class AppEntryGate extends StatefulWidget {
  const AppEntryGate({super.key});

  @override
  State<AppEntryGate> createState() => _AppEntryGateState();
}

class _AppEntryGateState extends State<AppEntryGate> {
  bool? _seenOnboarding;

  @override
  void initState() {
    super.initState();
    _loadFlag();
  }

  Future<void> _loadFlag() async {
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getBool(kHasSeenOnboardingKey) ?? false;
    if (mounted) {
      setState(() => _seenOnboarding = seen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final seen = _seenOnboarding;
    if (seen == null) {
      return Scaffold(
        backgroundColor: AppColors.sky,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.pets_rounded, size: 52, color: AppColors.ink),
              SizedBox(height: 12),
              Text(
                AppStrings.appName,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return seen ? const HomeShell() : const OnboardingScreen();
  }
}
