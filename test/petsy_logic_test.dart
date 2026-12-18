import 'package:flutter_test/flutter_test.dart';
import 'package:petsy_app/core/utils/geo_utils.dart';
import 'package:petsy_app/data/models/booking.dart';
import 'package:petsy_app/data/models/opening_hours.dart';
import 'package:petsy_app/data/models/pet.dart';
import 'package:petsy_app/data/models/pet_sitter.dart';
import 'package:petsy_app/data/models/service_type.dart';
import 'package:petsy_app/data/repositories/booking_repository.dart';
import 'package:petsy_app/data/repositories/groomer_repository.dart';
import 'package:petsy_app/data/repositories/pet_repository.dart';
import 'package:petsy_app/data/repositories/sitter_repository.dart';
import 'package:petsy_app/data/repositories/vet_repository.dart';
import 'package:petsy_app/data/services/location_service.dart';
import 'package:petsy_app/providers/booking_provider.dart';
import 'package:petsy_app/providers/pet_provider.dart';
import 'package:petsy_app/providers/services_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Haversine & ServicesProvider sorting/filtering', () {
    test(
      'haversineKm computes realistic distance between La Marsa and Carthage',
      () {
        final km = haversineKm(
          lat1: 36.8780,
          lng1: 10.3247,
          lat2: 36.8545,
          lng2: 10.3242,
        );
        expect(km, greaterThan(2.0));
        expect(km, lessThan(3.5));
      },
    );

    test('ServicesProvider starts with null service and loads sorted results on selectService', () async {
      final sp = ServicesProvider(
        MockVetRepository(),
        MockGroomerRepository(),
        MockSitterRepository(),
        LocationService(),
      );
      expect(sp.selectedService, isNull);
      expect(sp.visibleItems, isEmpty);

      await sp.selectService(ServiceType.vet);
      expect(sp.selectedService, ServiceType.vet);
      expect(sp.visibleItems, isNotEmpty);
      for (var i = 1; i < sp.visibleItems.length; i++) {
        expect(
          sp.visibleItems[i].distanceKm,
          greaterThanOrEqualTo(sp.visibleItems[i - 1].distanceKm),
        );
      }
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
      final monday10am = DateTime(2026, 12, 7, 10, 30);
      expect(hours.isOpenAt(monday10am), isTrue);
    });

    test('returns false after closing or on unscheduled day', () {
      final monday9pm = DateTime(2026, 12, 7, 21, 0);
      final sunday10am = DateTime(2026, 12, 6, 10, 0);
      expect(hours.isOpenAt(monday9pm), isFalse);
      expect(hours.isOpenAt(sunday10am), isFalse);
    });
  });

  group('Sitter filter and sort', () {
    final repo = MockSitterRepository();
    const sitters = [
      PetSitter(
        id: 's1',
        name: 'Amira B.',
        area: 'La Marsa',
        address: 'La Marsa',
        phone: '1',
        lat: 36.87,
        lng: 10.32,
        bio: 'Bio',
        pricePerDayTnd: 35,
        rating: 4.7,
        reviewCount: 2,
        services: ['Home visits'],
        acceptedPets: ['Cats'],
        supportsAtMyHome: true,
        supportsAtSitterHome: false,
        availabilitySummary: 'Daily',
        distanceKm: 1.0,
      ),
      PetSitter(
        id: 's2',
        name: 'Mehdi T.',
        area: 'Carthage',
        address: 'Carthage',
        phone: '2',
        lat: 36.85,
        lng: 10.32,
        bio: 'Bio',
        pricePerDayTnd: 45,
        rating: 4.9,
        reviewCount: 3,
        services: ["Boarding at sitter's home"],
        acceptedPets: ['Dogs'],
        supportsAtMyHome: false,
        supportsAtSitterHome: true,
        availabilitySummary: 'Daily',
        distanceKm: 3.2,
      ),
    ];

    test('filters atMyHome and atSitterHome', () {
      final atHome = repo.filterAndSort(
        all: sitters,
        query: '',
        filter: SitterFilter.atMyHome,
      );
      expect(atHome.map((s) => s.id).toList(), ['s1']);

      final atSitter = repo.filterAndSort(
        all: sitters,
        query: '',
        filter: SitterFilter.atSitterHome,
      );
      expect(atSitter.map((s) => s.id).toList(), ['s2']);
    });

    test('sorts topRated by rating descending', () {
      final top = repo.filterAndSort(
        all: sitters,
        query: '',
        filter: SitterFilter.topRated,
      );
      expect(top.map((s) => s.id).toList(), ['s2', 's1']);
    });
  });

  group('PetProvider deduplication', () {
    test('updates existing pet when name and type match', () async {
      SharedPreferences.setMockInitialValues({});
      final pp = PetProvider(LocalPetRepository());
      await pp.init();
      expect(pp.pets, isEmpty);

      await pp.upsertPet(name: 'Luna', type: PetType.cat, age: '2 years');
      expect(pp.pets.length, 1);

      await pp.upsertPet(name: 'luna', type: PetType.cat, age: '3 years');
      expect(pp.pets.length, 1);
      expect(pp.pets.first.age, '3 years');
    });
  });

  group('Booking price calculation & status transitions', () {
    test('grooming and pet sitting totals', () {
      expect(Booking.calculateTotal(servicePriceTnd: 45, atHome: false), 45);
      expect(Booking.calculateTotal(servicePriceTnd: 45, atHome: true), 55);
      expect(
        Booking.calculateTotal(servicePriceTnd: 35, days: 3, atHome: false),
        105,
      );
      expect(
        Booking.calculateTotal(servicePriceTnd: 35, days: 3, atHome: true),
        115,
      );
    });

    test(
      'enforces cancel and feedback rules across status transitions',
      () async {
        SharedPreferences.setMockInitialValues({});
        final provider = BookingProvider(LocalBookingRepository());
        final id = await provider.generateId();
        expect(id, startsWith('PC-'));

        final booking = Booking(
          id: id,
          type: BookingType.petSitting,
          providerId: 'sit-1',
          providerName: 'Amira B.',
          serviceName: 'Pet sitting',
          petName: 'Luna',
          petSpecies: 'Cat',
          startDateIso: '2026-12-15',
          timeSlot: 'Full day',
          locationAddress: 'La Marsa',
          servicePriceTnd: 35,
          totalTnd: 35,
          status: BookingStatus.pending,
          createdAt: DateTime(2026, 12, 10),
        );
        await provider.addBooking(booking);

        final fb = BookingFeedback(
          rating: 5,
          type: FeedbackType.compliment,
          reason: 'Great',
          comment: 'Loved the service!',
          createdAt: DateTime(2026, 12, 16),
        );
        expect(await provider.submitFeedback(id, fb), isFalse);

        await provider.advanceStatus(id);
        expect(provider.byId(id)!.status, BookingStatus.confirmed);

        await provider.advanceStatus(id);
        expect(provider.byId(id)!.status, BookingStatus.completed);
        expect(provider.byId(id)!.isPaid, isTrue);

        expect(await provider.cancelBooking(id), isFalse);
        expect(await provider.submitFeedback(id, fb), isTrue);
        expect(await provider.submitFeedback(id, fb), isFalse);
      },
    );

    test('recomputes provider average rating from stored feedback', () {
      final avg = BookingProvider.computeAverageRating(
        baseRating: 4.5,
        baseCount: 2,
        addedRatings: [5, 5],
      );
      expect(avg, 4.8);
    });
  });
}
