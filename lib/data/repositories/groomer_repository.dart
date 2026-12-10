import '../models/grooming_place.dart';
import '../models/grooming_service.dart';
import '../models/opening_hours.dart';

abstract class GroomerRepository {
  Future<List<GroomingPlace>> getGroomers();
}

class MockGroomerRepository implements GroomerRepository {
  static final _monSat9to19 = OpeningHours.weekdays(
    days: [
      DateTime.monday,
      DateTime.tuesday,
      DateTime.wednesday,
      DateTime.thursday,
      DateTime.friday,
      DateTime.saturday,
    ],
    openHour: 9,
    closeHour: 19,
    summary: 'Mon-Sat 09:00-19:00',
  );

  static final _tueSun10to19 = OpeningHours.weekdays(
    days: [
      DateTime.tuesday,
      DateTime.wednesday,
      DateTime.thursday,
      DateTime.friday,
      DateTime.saturday,
      DateTime.sunday,
    ],
    openHour: 10,
    closeHour: 19,
    summary: 'Tue-Sun 10:00-19:00',
  );

  static final _daily9to20 = OpeningHours.weekdays(
    days: [
      DateTime.monday,
      DateTime.tuesday,
      DateTime.wednesday,
      DateTime.thursday,
      DateTime.friday,
      DateTime.saturday,
      DateTime.sunday,
    ],
    openHour: 9,
    closeHour: 20,
    summary: 'Daily 09:00-20:00',
  );

  static const _standardServices = [
    GroomingService(
      id: 'srv-bath',
      name: 'Bath & brush',
      durationMinutes: 45,
      priceTnd: 25,
      supportsAtHome: true,
      supportsSalon: true,
    ),
    GroomingService(
      id: 'srv-cut',
      name: 'Haircut & style',
      durationMinutes: 60,
      priceTnd: 45,
      supportsAtHome: true,
      supportsSalon: true,
    ),
    GroomingService(
      id: 'srv-full',
      name: 'Full care package',
      durationMinutes: 90,
      priceTnd: 70,
      supportsAtHome: true,
      supportsSalon: true,
    ),
  ];

  static const _salonOnlyServices = [
    GroomingService(
      id: 'srv-bath-s',
      name: 'Bath & brush',
      durationMinutes: 45,
      priceTnd: 25,
      supportsAtHome: false,
      supportsSalon: true,
    ),
    GroomingService(
      id: 'srv-cut-s',
      name: 'Haircut & style',
      durationMinutes: 60,
      priceTnd: 45,
      supportsAtHome: false,
      supportsSalon: true,
    ),
    GroomingService(
      id: 'srv-full-s',
      name: 'Full care package',
      durationMinutes: 90,
      priceTnd: 70,
      supportsAtHome: false,
      supportsSalon: true,
    ),
  ];

  @override
  Future<List<GroomingPlace>> getGroomers() async {
    return [
      GroomingPlace(
        id: 'groom-1',
        name: 'Marsa Paw Spa',
        address: 'Avenue Taïeb Mhiri, La Marsa',
        phone: '+216 71 741 220',
        lat: 36.8794,
        lng: 10.3230,
        rating: 4.9,
        openingHours: _monSat9to19,
        supportsAtHome: true,
        servicesSummary: 'Bath, haircut & full care',
        services: _standardServices,
      ),
      GroomingPlace(
        id: 'groom-2',
        name: 'Carthage Pet Salon',
        address: 'Rue Didon, Carthage Salammbô',
        phone: '+216 71 730 890',
        lat: 36.8485,
        lng: 10.3210,
        rating: 4.7,
        openingHours: _tueSun10to19,
        supportsAtHome: false,
        servicesSummary: 'Salon bath & breed styling',
        services: _salonOnlyServices,
      ),
      GroomingPlace(
        id: 'groom-3',
        name: 'Sidi Bou Groomers',
        address: 'Rue Hédi Zarrouk, Sidi Bou Saïd',
        phone: '+216 71 746 110',
        lat: 36.8705,
        lng: 10.3382,
        rating: 4.8,
        openingHours: _daily9to20,
        supportsAtHome: true,
        servicesSummary: 'Mobile & salon grooming',
        services: _standardServices,
      ),
      GroomingPlace(
        id: 'groom-4',
        name: 'Gammarth Fluffy Studio',
        address: 'Zone Touristique, Gammarth',
        phone: '+216 71 749 901',
        lat: 36.9120,
        lng: 10.2950,
        rating: 4.6,
        openingHours: _monSat9to19,
        supportsAtHome: true,
        servicesSummary: 'Bath, nail trim & full care',
        services: _standardServices,
      ),
      GroomingPlace(
        id: 'groom-5',
        name: 'Lac 2 Pet Lounge',
        address: 'Rue de la Bourse, Les Berges du Lac 2',
        phone: '+216 71 193 450',
        lat: 36.8458,
        lng: 10.2735,
        rating: 4.8,
        openingHours: _daily9to20,
        supportsAtHome: false,
        servicesSummary: 'Cats & dogs styling salon',
        services: _salonOnlyServices,
      ),
      GroomingPlace(
        id: 'groom-6',
        name: 'Jardins Pet Wash',
        address: 'Avenue de Carthage, Jardins de Carthage',
        phone: '+216 71 774 300',
        lat: 36.8635,
        lng: 10.2852,
        rating: 4.5,
        openingHours: _monSat9to19,
        supportsAtHome: true,
        servicesSummary: 'Express bath & at-home care',
        services: _standardServices,
      ),
      GroomingPlace(
        id: 'groom-7',
        name: 'Aouina Happy Paws',
        address: 'Cité El Wahat, L’Aouina',
        phone: '+216 71 765 180',
        lat: 36.8572,
        lng: 10.2512,
        rating: 4.4,
        openingHours: _tueSun10to19,
        supportsAtHome: false,
        servicesSummary: 'Bath & deshedding treatments',
        services: _salonOnlyServices,
      ),
      GroomingPlace(
        id: 'groom-8',
        name: 'Menzah Pet Grooming',
        address: 'Avenue Tahar Ben Ammar, El Menzah 9',
        phone: '+216 71 880 415',
        lat: 36.8548,
        lng: 10.1552,
        rating: 4.7,
        openingHours: _monSat9to19,
        supportsAtHome: true,
        servicesSummary: 'Full care & home visits',
        services: _standardServices,
      ),
    ];
  }
}
