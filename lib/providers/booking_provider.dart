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

  List<Booking> get upcomingBookings => upcomingFrom(bookings);
  List<Booking> get pastBookings => pastFrom(bookings);
  List<Booking> get cancelledBookings => cancelledFrom(bookings);

  Booking? get nextUpcomingBooking =>
      upcomingBookings.isEmpty ? null : upcomingBookings.first;

  static List<Booking> upcomingFrom(List<Booking> all) {
    final list = all.where((b) => b.isUpcoming).toList();
    list.sort((a, b) {
      final dateCmp = a.startDateIso.compareTo(b.startDateIso);
      return dateCmp != 0 ? dateCmp : a.timeSlot.compareTo(b.timeSlot);
    });
    return list;
  }

  static List<Booking> pastFrom(List<Booking> all) {
    final list = all.where((b) => b.status == BookingStatus.completed).toList();
    list.sort((a, b) => b.startDateIso.compareTo(a.startDateIso));
    return list;
  }

  static List<Booking> cancelledFrom(List<Booking> all) {
    final list = all.where((b) => b.status == BookingStatus.cancelled).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<String> generateId() => _repository.nextBookingId();

  Future<Booking> addBooking(Booking booking) async {
    await _repository.saveBooking(booking);
    bookings = [booking, ...bookings];
    notifyListeners();
    return booking;
  }

  Future<bool> cancelBooking(String bookingId, {DateTime? now}) async {
    final target = byId(bookingId);
    if (target == null || !target.canCancel) return false;
    final updated = target.copyWith(
      status: BookingStatus.cancelled,
      cancelledAt: now ?? DateTime.now(),
    );
    await _repository.updateBooking(updated);
    bookings = bookings.map((b) => b.id == bookingId ? updated : b).toList();
    notifyListeners();
    return true;
  }

  /// Debug/test helper to advance a booking through Pending -> Confirmed -> Completed.
  Future<Booking?> advanceStatus(String bookingId, {DateTime? now}) async {
    final target = byId(bookingId);
    if (target == null) return null;
    final ts = now ?? DateTime.now();
    Booking updated;
    if (target.status == BookingStatus.pending) {
      updated = target.copyWith(
        status: BookingStatus.confirmed,
        confirmedAt: ts,
      );
    } else if (target.status == BookingStatus.confirmed) {
      updated = target.copyWith(
        status: BookingStatus.completed,
        completedAt: ts,
        isPaid: true,
      );
    } else {
      return null;
    }
    await _repository.updateBooking(updated);
    bookings = bookings.map((b) => b.id == bookingId ? updated : b).toList();
    notifyListeners();
    return updated;
  }

  Future<bool> submitFeedback(
    String bookingId,
    BookingFeedback feedback,
  ) async {
    final target = byId(bookingId);
    if (target == null || !target.canLeaveFeedback) return false;
    final updated = target.copyWith(feedback: feedback);
    await _repository.updateBooking(updated);
    bookings = bookings.map((b) => b.id == bookingId ? updated : b).toList();
    notifyListeners();
    return true;
  }

  Booking? byId(String id) {
    for (final b in bookings) {
      if (b.id == id) return b;
    }
    return null;
  }

  bool isSlotBooked({
    required String providerId,
    required String dateIso,
    required String timeSlot,
  }) {
    return bookings.any(
      (b) =>
          b.providerId == providerId &&
          b.startDateIso == dateIso &&
          b.timeSlot == timeSlot &&
          b.isUpcoming,
    );
  }

  List<BookingFeedback> feedbacksForProvider(String providerId) {
    return bookings
        .where((b) => b.providerId == providerId && b.feedback != null)
        .map((b) => b.feedback!)
        .toList();
  }

  /// Recomputes average rating combining base rating/count and stored feedback.
  double recomputeProviderRating({
    required String providerId,
    required double baseRating,
    required int baseCount,
  }) {
    return computeAverageRating(
      baseRating: baseRating,
      baseCount: baseCount,
      addedRatings: feedbacksForProvider(providerId)
          .map((f) => f.rating)
          .toList(),
    );
  }

  static double computeAverageRating({
    required double baseRating,
    required int baseCount,
    required List<int> addedRatings,
  }) {
    if (addedRatings.isEmpty) return baseRating;
    final baseSum = baseRating * baseCount;
    final addedSum = addedRatings.fold<int>(0, (acc, r) => acc + r);
    final totalCount = baseCount + addedRatings.length;
    if (totalCount == 0) return baseRating;
    return double.parse(((baseSum + addedSum) / totalCount).toStringAsFixed(1));
  }
}
