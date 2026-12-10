import 'package:flutter_test/flutter_test.dart';
import 'package:petsy_app/core/utils/geo_utils.dart';
import 'package:petsy_app/data/models/booking.dart';
import 'package:petsy_app/data/models/opening_hours.dart';
import 'package:petsy_app/data/models/vet.dart';
import 'package:petsy_app/providers/vet_provider.dart';

void main() {
  group('Haversine & distance sorting', () {
    test('haversineKm computes realistic distance between La Marsa and Carthage', () {
      final km = haversineKm(
        lat1: 36.8780,
        lng1: 10.3247,
        lat2: 36.8545,
        lng2: 10.3242,
      );
      expect(km, greaterThan(2.0));
      expect(km, lessThan(3.5));
    });

    test('filterAndSortVets sorts by distance ascending', () {
      const hours = OpeningHours(is24x7: true, displaySummary: '24/7');
      final vets = [
        const Vet(
          id: 'far',
          name: 'Far Clinic',
          address: 'Tunis',
          phone: '1',
          lat: 36.8,
          lng: 10.1,
          rating: 4.5,
          openingHours: hours,
          distanceKm: 12.4,
        ),
        const Vet(
          id: 'near',
          name: 'Near Clinic',
          address: 'La Marsa',
          phone: '2',
          lat: 36.87,
          lng: 10.32,
          rating: 4.8,
          openingHours: hours,
          distanceKm: 0.6,
        ),
      ];

      final sorted = VetProvider.filterAndSortVets(
        all: vets,
        query: '',
        filter: VetFilter.nearest,
        now: DateTime(2026, 12, 7, 10, 0),
      );
      expect(sorted.map((v) => v.id).toList(), ['near', 'far']);
    });
  });

  group('OpeningHours open-now logic', () {
    final hours = OpeningHours.weekdays(
      days: [DateTime.monday, DateTime.tuesday],
      openHour: 8,
      closeHour: 20,
      summary: 'Mon-Tue 08:00-20:00',
    );

    test('returns true during open hours on scheduled weekday', () {
      final monday10am = DateTime(2026, 12, 7, 10, 30); // Monday
      expect(hours.isOpenAt(monday10am), isTrue);
    });

    test('returns false after closing or on unscheduled day', () {
      final monday9pm = DateTime(2026, 12, 7, 21, 0);
      final sunday10am = DateTime(2026, 12, 6, 10, 0); // Sunday
      expect(hours.isOpenAt(monday9pm), isFalse);
      expect(hours.isOpenAt(sunday10am), isFalse);
    });

    test('24/7 hours always return true', () {
      const open247 = OpeningHours(is24x7: true, displaySummary: 'Open 24/7');
      expect(open247.isOpenAt(DateTime(2026, 12, 6, 3, 0)), isTrue);
    });
  });

  group('Search filtering', () {
    const hours = OpeningHours(is24x7: true, displaySummary: '24/7');
    final vets = [
      const Vet(
        id: '1',
        name: 'Sidi Bou Saïd Veterinary Studio',
        address: 'Avenue 14 Janvier, Sidi Bou Saïd',
        phone: '1',
        lat: 36.86,
        lng: 10.34,
        rating: 4.7,
        openingHours: hours,
        specialties: ['Dentistry', 'Microchipping'],
        distanceKm: 1.5,
      ),
      const Vet(
        id: '2',
        name: 'Carthage Animal Hospital',
        address: 'Avenue de la République',
        phone: '2',
        lat: 36.85,
        lng: 10.32,
        rating: 4.9,
        openingHours: hours,
        specialties: ['Emergency care'],
        distanceKm: 2.5,
      ),
    ];

    test('matches case-insensitively and accent-insensitively', () {
      final byAccent = VetProvider.filterAndSortVets(
        all: vets,
        query: 'said',
        filter: VetFilter.nearest,
        now: DateTime(2026, 12, 7, 10, 0),
      );
      expect(byAccent.length, 1);
      expect(byAccent.first.id, '1');

      final bySpecialty = VetProvider.filterAndSortVets(
        all: vets,
        query: 'emergency',
        filter: VetFilter.nearest,
        now: DateTime(2026, 12, 7, 10, 0),
      );
      expect(bySpecialty.length, 1);
      expect(bySpecialty.first.id, '2');
    });

    test('returns empty list when no match', () {
      final none = VetProvider.filterAndSortVets(
        all: vets,
        query: 'nonexistent',
        filter: VetFilter.nearest,
        now: DateTime(2026, 12, 7, 10, 0),
      );
      expect(none, isEmpty);
    });
  });

  group('Booking price calculation', () {
    test('calculates total without at-home fee', () {
      expect(
        Booking.calculateTotal(servicePriceTnd: 45, atHome: false),
        45,
      );
    });

    test('adds 10 TND at-home fee when toggled', () {
      expect(
        Booking.calculateTotal(servicePriceTnd: 45, atHome: true),
        55,
      );
    });
  });
}
