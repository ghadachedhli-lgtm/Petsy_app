import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/booking.dart';

abstract class BookingRepository {
  Future<List<Booking>> getBookings();
  Future<void> saveBooking(Booking booking);
  Future<void> cancelBooking(String bookingId);
}

class LocalBookingRepository implements BookingRepository {
  static const _storageKey = 'petsy_bookings_v1';

  @override
  Future<List<Booking>> getBookings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => Booking.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> saveBooking(Booking booking) async {
    final all = await getBookings();
    final updated = [booking, ...all];
    await _persist(updated);
  }

  @override
  Future<void> cancelBooking(String bookingId) async {
    final all = await getBookings();
    final updated = all
        .map((b) =>
            b.id == bookingId ? b.copyWith(status: BookingStatus.cancelled) : b)
        .toList();
    await _persist(updated);
  }

  Future<void> _persist(List<Booking> bookings) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(bookings.map((b) => b.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}
