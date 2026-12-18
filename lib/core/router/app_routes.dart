import 'package:flutter/material.dart';

import '../../data/models/booking.dart';
import '../../features/bookings/booking_confirmation_screen.dart';
import '../../features/bookings/booking_detail_screen.dart';
import '../../features/bookings/booking_screen.dart';
import '../../features/bookings/feedback_screen.dart';
import '../../features/grooming/grooming_detail_screen.dart';
import '../../features/sitting/book_sitting_screen.dart';
import '../../features/sitting/sitter_detail_screen.dart';
import '../../features/vets/vet_detail_screen.dart';

class AppRoutes {
  static const vetDetail = '/vets/detail';
  static const groomingDetail = '/grooming/detail';
  static const sitterDetail = '/sitting/detail';
  static const bookSitting = '/sitting/book';
  static const booking = '/booking';
  static const bookingConfirmation = '/booking/confirmation';
  static const bookingDetail = '/booking/detail';
  static const feedback = '/booking/feedback';

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case vetDetail:
        final vetId = settings.arguments as String;
        return MaterialPageRoute(builder: (_) => VetDetailScreen(vetId: vetId));
      case groomingDetail:
        final placeId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => GroomingDetailScreen(placeId: placeId),
        );
      case sitterDetail:
        final sitterId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => SitterDetailScreen(sitterId: sitterId),
        );
      case bookSitting:
        final sitterId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => BookSittingScreen(sitterId: sitterId),
        );
      case booking:
        final args = settings.arguments as BookingScreenArgs;
        return MaterialPageRoute(builder: (_) => BookingScreen(args: args));
      case bookingConfirmation:
        final b = settings.arguments as Booking;
        return MaterialPageRoute(
          builder: (_) => BookingConfirmationScreen(booking: b),
        );
      case bookingDetail:
        final bookingId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => BookingDetailScreen(bookingId: bookingId),
        );
      case feedback:
        final bookingId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => FeedbackScreen(bookingId: bookingId),
        );
      default:
        return null;
    }
  }
}
