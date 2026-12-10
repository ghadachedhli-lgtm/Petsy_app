import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:petsy_app/data/repositories/booking_repository.dart';
import 'package:petsy_app/data/repositories/groomer_repository.dart';
import 'package:petsy_app/data/repositories/vet_repository.dart';
import 'package:petsy_app/data/services/auth_service.dart';
import 'package:petsy_app/data/services/location_service.dart';
import 'package:petsy_app/main.dart';
import 'package:petsy_app/providers/auth_provider.dart';
import 'package:petsy_app/providers/booking_provider.dart';
import 'package:petsy_app/providers/grooming_provider.dart';
import 'package:petsy_app/providers/vet_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('PetsyApp renders onboarding when logged out', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    GoogleFonts.config.allowRuntimeFetching = false;

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider(AuthService())..init()),
          ChangeNotifierProvider(
            create: (_) => VetProvider(MockVetRepository(), LocationService()),
          ),
          ChangeNotifierProvider(
            create: (_) => GroomingProvider(MockGroomerRepository(), LocationService()),
          ),
          ChangeNotifierProvider(
            create: (_) => BookingProvider(LocalBookingRepository())..init(),
          ),
        ],
        child: const PetsyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Petsy'), findsOneWidget);
  });
}
