import '../models/opening_hours.dart';
import '../models/vet.dart';

abstract class VetRepository {
  Future<List<Vet>> getVets();
}

class MockVetRepository implements VetRepository {
  static final _monSat8to20 = OpeningHours.weekdays(
    days: [
      DateTime.monday,
      DateTime.tuesday,
      DateTime.wednesday,
      DateTime.thursday,
      DateTime.friday,
      DateTime.saturday,
    ],
    openHour: 8,
    closeHour: 20,
    summary: 'Mon-Sat 08:00-20:00',
  );

  static final _monSat9to18 = OpeningHours.weekdays(
    days: [
      DateTime.monday,
      DateTime.tuesday,
      DateTime.wednesday,
      DateTime.thursday,
      DateTime.friday,
      DateTime.saturday,
    ],
    openHour: 9,
    closeHour: 18,
    summary: 'Mon-Sat 09:00-18:00',
  );

  static final _tueSun9to19 = OpeningHours.weekdays(
    days: [
      DateTime.tuesday,
      DateTime.wednesday,
      DateTime.thursday,
      DateTime.friday,
      DateTime.saturday,
      DateTime.sunday,
    ],
    openHour: 9,
    closeHour: 19,
    summary: 'Tue-Sun 09:00-19:00',
  );

  static final _daily8to22 = OpeningHours.weekdays(
    days: [
      DateTime.monday,
      DateTime.tuesday,
      DateTime.wednesday,
      DateTime.thursday,
      DateTime.friday,
      DateTime.saturday,
      DateTime.sunday,
    ],
    openHour: 8,
    closeHour: 22,
    summary: 'Daily 08:00-22:00',
  );

  static const _open247 = OpeningHours(
    is24x7: true,
    displaySummary: 'Open 24/7',
  );

  @override
  Future<List<Vet>> getVets() async {
    return [
      Vet(
        id: 'vet-1',
        name: 'La Marsa Vet Clinic',
        address: 'Rue Habib Bourguiba, La Marsa',
        phone: '+216 71 740 000',
        lat: 36.8788,
        lng: 10.3256,
        rating: 4.8,
        openingHours: _monSat8to20,
        is24x7: true,
        isEmergency: true,
        specialties: const ['Vaccination', 'Surgery', 'Dentistry'],
        shortDescription: 'Small animals · Emergency',
        consultationFeeTnd: 55,
      ),
      Vet(
        id: 'vet-2',
        name: 'Carthage Animal Hospital',
        address: 'Avenue de la République, Carthage',
        phone: '+216 71 731 420',
        lat: 36.8545,
        lng: 10.3242,
        rating: 4.9,
        openingHours: _open247,
        is24x7: true,
        isEmergency: true,
        specialties: const ['Emergency care', 'Surgery', 'Radiology'],
        shortDescription: 'Emergency care · 24/7',
        consultationFeeTnd: 65,
      ),
      Vet(
        id: 'vet-3',
        name: 'Gammarth Pet Care',
        address: 'Route de Gammarth, La Marsa',
        phone: '+216 71 748 112',
        lat: 36.9062,
        lng: 10.3018,
        rating: 4.6,
        openingHours: _monSat9to18,
        specialties: const ['Vaccination', 'Dermatology', 'Nutrition'],
        shortDescription: 'Small animals · Wellness',
        consultationFeeTnd: 45,
      ),
      Vet(
        id: 'vet-4',
        name: 'Sidi Bou Saïd Veterinary Studio',
        address: 'Avenue 14 Janvier, Sidi Bou Saïd',
        phone: '+216 71 749 305',
        lat: 36.8687,
        lng: 10.3417,
        rating: 4.7,
        openingHours: _tueSun9to19,
        specialties: const ['Cats & Dogs', 'Dentistry', 'Microchipping'],
        shortDescription: 'Small animals · Dentistry',
        consultationFeeTnd: 50,
      ),
      Vet(
        id: 'vet-5',
        name: 'Lac 2 Veterinary Center',
        address: 'Rue du Lac Constance, Les Berges du Lac 2',
        phone: '+216 71 190 880',
        lat: 36.8439,
        lng: 10.2682,
        rating: 4.8,
        openingHours: _daily8to22,
        isEmergency: true,
        specialties: const ['Emergency care', 'Orthopedics', 'Ultrasound'],
        shortDescription: 'Emergency care · Diagnostics',
        consultationFeeTnd: 60,
      ),
      Vet(
        id: 'vet-6',
        name: 'Le Kram Animal Clinic',
        address: 'Avenue Habib Bourguiba, Le Kram',
        phone: '+216 71 275 410',
        lat: 36.8352,
        lng: 10.3125,
        rating: 4.4,
        openingHours: _monSat8to20,
        specialties: const ['Vaccination', 'General medicine'],
        shortDescription: 'Small animals',
        consultationFeeTnd: 40,
      ),
      Vet(
        id: 'vet-7',
        name: 'Les Jardins de Carthage Vet',
        address: 'Résidence Jasmin, Jardins de Carthage',
        phone: '+216 71 776 540',
        lat: 36.8620,
        lng: 10.2895,
        rating: 4.7,
        openingHours: _monSat9to18,
        specialties: const ['Exotic pets', 'Vaccination', 'Surgery'],
        shortDescription: 'Small & exotic animals',
        consultationFeeTnd: 50,
      ),
      Vet(
        id: 'vet-8',
        name: 'Aouina Pet Emergency',
        address: 'Avenue Khaled Ibn El Walid, L’Aouina',
        phone: '+216 71 762 900',
        lat: 36.8540,
        lng: 10.2468,
        rating: 4.5,
        openingHours: _open247,
        is24x7: true,
        isEmergency: true,
        specialties: const ['Emergency care', 'ICU', 'Surgery'],
        shortDescription: 'Emergency care · 24/7',
        consultationFeeTnd: 60,
      ),
      Vet(
        id: 'vet-9',
        name: 'Menzah 6 Animal Care',
        address: 'Avenue Othman Ibn Affane, El Menzah 6',
        phone: '+216 71 234 560',
        lat: 36.8505,
        lng: 10.1680,
        rating: 4.6,
        openingHours: _monSat8to20,
        specialties: const ['Cardiology', 'Dentistry', 'Vaccination'],
        shortDescription: 'Small animals · Cardiology',
        consultationFeeTnd: 50,
      ),
      Vet(
        id: 'vet-10',
        name: 'Ennasr Vet Clinic',
        address: 'Avenue Hédi Nouira, Ennasr 2',
        phone: '+216 70 821 310',
        lat: 36.8615,
        lng: 10.1610,
        rating: 4.5,
        openingHours: _tueSun9to19,
        specialties: const ['Vaccination', 'Ophthalmology', 'Surgery'],
        shortDescription: 'Small animals · Ophthalmology',
        consultationFeeTnd: 50,
      ),
    ];
  }
}
