import 'package:flutter/foundation.dart';
import '../data/models/booking.dart';
import '../data/repositories/booking_repository.dart';

class BookingProvider extends ChangeNotifier {
  final BookingRepository _repository;
  BookingProvider(this._repository);

  List<Booking> bookings = [];
  bool loading = false;

  Future<void> init() async {
    loading = true;
    notifyListeners();
    bookings = await _repository.getBookings();
    loading = false;
    notifyListeners();
  }

  Future<Booking> addBooking(Booking booking) async {
    await _repository.saveBooking(booking);
    bookings = [booking, ...bookings];
    notifyListeners();
    return booking;
  }

  Future<void> cancelBooking(String bookingId) async {
    await _repository.cancelBooking(bookingId);
    bookings = bookings
        .map((b) =>
            b.id == bookingId ? b.copyWith(status: BookingStatus.cancelled) : b)
        .toList();
    notifyListeners();
  }

  bool isSlotBooked({
    required String placeId,
    required String dateIso,
    required String timeSlot,
  }) {
    return bookings.any((b) =>
        b.placeId == placeId &&
        b.dateIso == dateIso &&
        b.timeSlot == timeSlot &&
        b.status == BookingStatus.upcoming);
  }
}
