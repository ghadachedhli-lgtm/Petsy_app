import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/booking.dart';

abstract class BookingRepository {
  Future<List<Booking>> getBookings();
  Future<Booking> saveBooking(Booking booking);
  Future<Booking> updateBooking(Booking booking);
  Future<String> nextBookingId();
}

class LocalBookingRepository implements BookingRepository {
  static const _storageKey = 'petsy_bookings_v2';
  static const _counterKey = 'petsy_booking_counter_v2';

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
  Future<Booking> saveBooking(Booking booking) async {
    final all = await getBookings();
    final updated = [booking, ...all];
    await _persist(updated);
    return booking;
  }

  @override
  Future<Booking> updateBooking(Booking booking) async {
    final all = await getBookings();
    final updated = all.map((b) => b.id == booking.id ? booking : b).toList();
    await _persist(updated);
    return booking;
  }

  @override
  Future<String> nextBookingId() async {
    final prefs = await SharedPreferences.getInstance();
    final next = (prefs.getInt(_counterKey) ?? 1000) + 1;
    await prefs.setInt(_counterKey, next);
    return 'PC-$next';
  }

  Future<void> _persist(List<Booking> bookings) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(bookings.map((b) => b.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}
