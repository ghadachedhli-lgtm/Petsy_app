import '../../core/utils/formatters.dart';
import '../../core/utils/text_utils.dart';
import '../models/pet_sitter.dart';

enum SitterFilter { nearest, topRated, atMyHome, atSitterHome }

abstract class SitterRepository {
  Future<List<PetSitter>> getSitters();

  List<PetSitter> filterAndSort({
    required List<PetSitter> all,
    required String query,
    required SitterFilter filter,
  });
}

class MockSitterRepository implements SitterRepository {
  @override
  List<PetSitter> filterAndSort({
    required List<PetSitter> all,
    required String query,
    required SitterFilter filter,
  }) {
    final filtered = all.where((s) {
      final matchesQuery = matchesNormalizedQuery(query, [
        s.name,
        s.area,
        s.address,
        ...s.services,
        ...s.acceptedPets,
      ]);
      if (!matchesQuery) return false;
      switch (filter) {
        case SitterFilter.nearest:
        case SitterFilter.topRated:
          return true;
        case SitterFilter.atMyHome:
          return s.supportsAtMyHome;
        case SitterFilter.atSitterHome:
          return s.supportsAtSitterHome;
      }
    }).toList();

    if (filter == SitterFilter.topRated) {
      filtered.sort((a, b) {
        final cmp = b.rating.compareTo(a.rating);
        return cmp != 0 ? cmp : a.distanceKm.compareTo(b.distanceKm);
      });
    } else {
      filtered.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    }
    return filtered;
  }

  @override
  Future<List<PetSitter>> getSitters() async {
    final today = DateTime.now();
    final blockedDay3 = formatDateIso(today.add(const Duration(days: 3)));
    final blockedDay4 = formatDateIso(today.add(const Duration(days: 4)));

    return [
      PetSitter(
        id: 'sit-1',
        name: 'Amira B.',
        area: 'La Marsa',
        address: 'Rue du Parc, La Marsa',
        phone: '+216 22 410 890',
        lat: 36.8790,
        lng: 10.3262,
        bio: 'Veterinary student with 4 years of experience caring for cats and small dogs in a calm apartment near the beach.',
        pricePerDayTnd: 35,
        homeVisitFeeTnd: 10,
        rating: 4.9,
        reviewCount: 2,
        services: const [
          "Boarding at sitter's home",
          'Home visits',
          'Dog walking',
        ],
        acceptedPets: const ['Cats', 'Dogs'],
        supportsAtMyHome: true,
        supportsAtSitterHome: true,
        isVerified: true,
        blockedDateIsos: [blockedDay3],
        availabilitySummary: 'Available daily · 08:00-20:00',
        reviews: [
          SitterReview(
            authorName: 'Salma K.',
            rating: 5,
            comment:
                'Amira sent daily photo updates and took great care of Luna!',
            createdAt: today.subtract(const Duration(days: 6)),
          ),
          SitterReview(
            authorName: 'Youssef M.',
            rating: 5,
            comment: 'Very reliable and gentle with shy cats.',
            createdAt: today.subtract(const Duration(days: 15)),
          ),
        ],
      ),
      PetSitter(
        id: 'sit-2',
        name: 'Mehdi T.',
        area: 'Carthage',
        address: 'Avenue Habib Bourguiba, Carthage',
        phone: '+216 55 312 400',
        lat: 36.8555,
        lng: 10.3230,
        bio: 'Experienced dog handler offering active walks, fenced garden boarding, and medication administration.',
        pricePerDayTnd: 45,
        homeVisitFeeTnd: 10,
        rating: 4.8,
        reviewCount: 1,
        services: const ["Boarding at sitter's home", 'Dog walking'],
        acceptedPets: const ['Dogs'],
        supportsAtMyHome: false,
        supportsAtSitterHome: true,
        isVerified: true,
        blockedDateIsos: [blockedDay4],
        availabilitySummary: 'Available Mon-Sun · Fenced yard',
        reviews: [
          SitterReview(
            authorName: 'Karim H.',
            rating: 5,
            comment: 'Max loved the garden and long morning walks.',
            createdAt: today.subtract(const Duration(days: 9)),
          ),
        ],
      ),
      PetSitter(
        id: 'sit-3',
        name: 'Ines R.',
        area: 'Sidi Bou Saïd',
        address: 'Rue Hédi Zarrouk, Sidi Bou Saïd',
        phone: '+216 24 780 115',
        lat: 36.8695,
        lng: 10.3402,
        bio: 'Dedicated cat & small-pet sitter specializing in stress-free home visits and feeding routines.',
        pricePerDayTnd: 30,
        homeVisitFeeTnd: 10,
        rating: 4.7,
        reviewCount: 1,
        services: const ['Home visits', "Boarding at sitter's home"],
        acceptedPets: const ['Cats', 'Rabbits'],
        supportsAtMyHome: true,
        supportsAtSitterHome: true,
        isVerified: true,
        availabilitySummary: 'Flexible · Morning & evening visits',
        reviews: [
          SitterReview(
            authorName: 'Nour B.',
            rating: 5,
            comment: 'Followed our feeding instructions to the letter.',
            createdAt: today.subtract(const Duration(days: 12)),
          ),
        ],
      ),
      PetSitter(
        id: 'sit-4',
        name: 'Sami G.',
        area: 'Les Berges du Lac 2',
        address: 'Rue du Lac Huron, Lac 2',
        phone: '+216 98 220 310',
        lat: 36.8448,
        lng: 10.2705,
        bio: 'Full-time remote worker who loves hosting dogs and cats, with 3 walks per day included.',
        pricePerDayTnd: 40,
        homeVisitFeeTnd: 10,
        rating: 4.6,
        reviewCount: 1,
        services: const [
          "Boarding at sitter's home",
          'Home visits',
          'Dog walking',
        ],
        acceptedPets: const ['Dogs', 'Cats'],
        supportsAtMyHome: true,
        supportsAtSitterHome: true,
        isVerified: true,
        availabilitySummary: 'Available all week',
        reviews: [
          SitterReview(
            authorName: 'Meriem L.',
            rating: 5,
            comment: 'Super communicative and punctual.',
            createdAt: today.subtract(const Duration(days: 20)),
          ),
        ],
      ),
      PetSitter(
        id: 'sit-5',
        name: 'Yasmine D.',
        area: 'Gammarth',
        address: 'Route du Relais, Gammarth',
        phone: '+216 21 609 440',
        lat: 36.9070,
        lng: 10.2990,
        bio: 'Mobile pet sitter who comes directly to your home so your pets stay comfortable in their own space.',
        pricePerDayTnd: 32,
        homeVisitFeeTnd: 10,
        rating: 4.9,
        reviewCount: 1,
        services: const ['Home visits', 'Dog walking'],
        acceptedPets: const ['Cats', 'Dogs'],
        supportsAtMyHome: true,
        supportsAtSitterHome: false,
        isVerified: true,
        availabilitySummary: 'Home visits only · 07:30-21:00',
        reviews: [
          SitterReview(
            authorName: 'Aziz S.',
            rating: 5,
            comment: 'Best home-visit sitter in Gammarth!',
            createdAt: today.subtract(const Duration(days: 4)),
          ),
        ],
      ),
      PetSitter(
        id: 'sit-6',
        name: 'Omar Z.',
        area: 'Jardins de Carthage',
        address: 'Avenue de Carthage, Jardins de Carthage',
        phone: '+216 50 912 330',
        lat: 36.8610,
        lng: 10.2870,
        bio: 'Calm, pet-friendly home with experience caring for senior dogs and special-diet pets.',
        pricePerDayTnd: 38,
        homeVisitFeeTnd: 10,
        rating: 4.5,
        reviewCount: 1,
        services: const ["Boarding at sitter's home", 'Dog walking'],
        acceptedPets: const ['Dogs', 'Cats'],
        supportsAtMyHome: false,
        supportsAtSitterHome: true,
        isVerified: false,
        availabilitySummary: 'Weekends & weekdays',
        reviews: [
          SitterReview(
            authorName: 'Hela F.',
            rating: 4,
            comment: 'Great care for our senior beagle.',
            createdAt: today.subtract(const Duration(days: 18)),
          ),
        ],
      ),
    ];
  }
}
