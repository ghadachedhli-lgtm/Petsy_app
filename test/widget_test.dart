import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:petsy_app/core/l10n/app_strings.dart';
import 'package:petsy_app/core/widgets/services_map/service_pin.dart';
import 'package:petsy_app/data/models/booking.dart';
import 'package:petsy_app/data/models/service_type.dart';
import 'package:petsy_app/data/repositories/booking_repository.dart';
import 'package:petsy_app/data/repositories/groomer_repository.dart';
import 'package:petsy_app/data/repositories/pet_repository.dart';
import 'package:petsy_app/data/repositories/sitter_repository.dart';
import 'package:petsy_app/data/repositories/vet_repository.dart';
import 'package:petsy_app/data/services/location_service.dart';
import 'package:petsy_app/features/bookings/booking_detail_screen.dart';
import 'package:petsy_app/features/home/home_shell.dart';
import 'package:petsy_app/features/onboarding/onboarding_screen.dart';
import 'package:petsy_app/main.dart';
import 'package:petsy_app/providers/booking_provider.dart';
import 'package:petsy_app/providers/home_tab_provider.dart';
import 'package:petsy_app/providers/pet_provider.dart';
import 'package:petsy_app/providers/services_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrapWithProviders(Widget child, {BookingProvider? bookingProvider}) {
  return MultiProvider(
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
      if (bookingProvider != null)
        ChangeNotifierProvider.value(value: bookingProvider)
      else
        ChangeNotifierProvider(
          create: (_) => BookingProvider(LocalBookingRepository())..init(),
        ),
    ],
    child: MaterialApp(home: child),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'First launch shows OnboardingScreen, Next/Back/Get started work, and no idle animation runs',
    (tester) async {
      await tester.pumpWidget(_wrapWithProviders(const AppEntryGate()));
      // pumpAndSettle proves no repeating idle animation is running
      await tester.pumpAndSettle();

      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);

      // Tap Next -> Page 2
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Get started'), findsOneWidget);

      // Tap Back -> Page 1
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Next'), findsOneWidget);

      // Small drag (< halfway) snaps back to Page 1
      await tester.drag(find.byType(OnboardingScreen), const Offset(-80, 0));
      await tester.pumpAndSettle();
      expect(find.text('Next'), findsOneWidget);

      // Large drag (> halfway on 800px test viewport) completes transition to Page 2
      await tester.drag(find.byType(OnboardingScreen), const Offset(-500, 0));
      await tester.pumpAndSettle();
      expect(find.text('Get started'), findsOneWidget);

      // Tap Get started -> opens HomeShell & sets flag
      await tester.tap(find.text('Get started'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(HomeShell), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(kHasSeenOnboardingKey), isTrue);
    },
  );

  testWidgets('Skip sets hasSeenOnboarding and opens HomeShell', (
    tester,
  ) async {
    await tester.pumpWidget(_wrapWithProviders(const AppEntryGate()));
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.text('Skip'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(HomeShell), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(kHasSeenOnboardingKey), isTrue);
  });

  testWidgets('Second launch skips onboarding when hasSeenOnboarding is true', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({kHasSeenOnboardingKey: true});
    await tester.pumpWidget(_wrapWithProviders(const AppEntryGate()));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(HomeShell), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);
  });

  testWidgets('HomeShell switches between 4 bottom nav tabs', (tester) async {
    await tester.pumpWidget(_wrapWithProviders(const HomeShell()));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(AppStrings.homeServicesTitle), findsOneWidget);

    await tester.tap(find.byIcon(Icons.explore_rounded));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(AppStrings.chooseServiceEmptyTitle), findsOneWidget);

    await tester.tap(find.byIcon(Icons.calendar_today_rounded));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(AppStrings.myBookingsTitle), findsOneWidget);

    await tester.tap(find.byIcon(Icons.person_rounded));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(AppStrings.aboutPetsy), findsOneWidget);
    expect(find.text(AppStrings.logOut), findsOneWidget);
  });

  testWidgets(
    'HomeScreen displays search bar, services without My Bookings card, and Profile Log out clears session',
    (tester) async {
      SharedPreferences.setMockInitialValues({kHasSeenOnboardingKey: true});
      await tester.pumpWidget(_wrapWithProviders(const HomeShell()));
      await tester.pump(const Duration(milliseconds: 300));

      // Search bar and services present
      expect(find.text(AppStrings.homeSearchHint), findsOneWidget);
      expect(find.text(AppStrings.shortcutFindVet), findsOneWidget);
      expect(find.text(AppStrings.shortcutGrooming), findsOneWidget);
      expect(find.text(AppStrings.shortcutPetSitting), findsOneWidget);

      // Switch to Profile and tap Log out
      await tester.tap(find.byIcon(Icons.person_rounded));
      await tester.pump(const Duration(milliseconds: 300));

      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, -300),
      );
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.text(AppStrings.logOut));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Confirmation dialog shown
      expect(find.text('Log out?'), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(AppStrings.logOut),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(OnboardingScreen), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(kHasSeenOnboardingKey), isFalse);
    },
  );

  testWidgets('BookingDetailScreen displays correct buttons per status', (
    tester,
  ) async {
    final bp = BookingProvider(LocalBookingRepository());
    final pendingBooking = Booking(
      id: 'PC-1001',
      type: BookingType.grooming,
      providerId: 'groom-1',
      providerName: 'Marsa Paw Spa',
      serviceName: 'Bath & brush',
      petName: 'Luna',
      petSpecies: 'Cat',
      startDateIso: '2026-12-18',
      timeSlot: '10:30',
      locationAddress: 'La Marsa',
      servicePriceTnd: 25,
      totalTnd: 25,
      status: BookingStatus.pending,
      createdAt: DateTime(2026, 12, 10),
    );
    await bp.addBooking(pendingBooking);

    await tester.pumpWidget(
      _wrapWithProviders(
        const BookingDetailScreen(bookingId: 'PC-1001'),
        bookingProvider: bp,
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.cancelBooking), findsOneWidget);
    expect(find.text(AppStrings.leaveFeedback), findsNothing);

    await bp.advanceStatus('PC-1001');
    await bp.advanceStatus('PC-1001');
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.leaveFeedback), findsOneWidget);
    expect(find.text(AppStrings.cancelBooking), findsNothing);
  });

  testWidgets(
    'ServicePin loads correct PNG asset per ServiceType and scales when selected',
    (tester) async {
      for (final type in ServiceType.values) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: ServicePin(
                  serviceType: type,
                  placeName: 'Test ${type.label}',
                  selected: true,
                  show24Badge: type == ServiceType.vet,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final image = tester.widget<Image>(find.byType(Image));
        expect((image.image as AssetImage).assetName, type.pinAsset);

        final scale = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
        expect(scale.scale, 1.25);

        if (type == ServiceType.vet) {
          expect(find.text('24'), findsOneWidget);
        }
      }
    },
  );
}
