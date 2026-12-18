import 'package:flutter/foundation.dart';

import '../data/models/pet.dart';
import '../data/repositories/pet_repository.dart';

class PetProvider extends ChangeNotifier {
  final PetRepository _repository;
  PetProvider(this._repository);

  List<Pet> pets = [];
  bool loading = false;

  Future<void> init() async {
    loading = true;
    notifyListeners();
    pets = await _repository.getPets();
    loading = false;
    notifyListeners();
  }

  /// Saves or updates a pet, avoiding duplicates by normalized (name + type).
  Future<Pet> upsertPet({
    String? existingId,
    required String name,
    required PetType type,
    String? speciesOther,
    String? age,
    String? notes,
  }) async {
    final cleanName = name.trim();
    final cleanOther = (speciesOther == null || speciesOther.trim().isEmpty)
        ? null
        : speciesOther.trim();
    final cleanAge = (age == null || age.trim().isEmpty) ? null : age.trim();
    final cleanNotes = (notes == null || notes.trim().isEmpty)
        ? null
        : notes.trim();

    final matchIndex = pets.indexWhere((p) {
      if (existingId != null && p.id == existingId) return true;
      return p.name.toLowerCase() == cleanName.toLowerCase() && p.type == type;
    });

    late final Pet saved;
    if (matchIndex >= 0) {
      saved = pets[matchIndex].copyWith(
        name: cleanName,
        type: type,
        speciesOther: cleanOther,
        age: cleanAge,
        notes: cleanNotes,
      );
      pets = [
        for (var i = 0; i < pets.length; i++)
          if (i == matchIndex) saved else pets[i],
      ];
    } else {
      saved = Pet(
        id: 'pet-${DateTime.now().millisecondsSinceEpoch}',
        name: cleanName,
        type: type,
        speciesOther: cleanOther,
        age: cleanAge,
        notes: cleanNotes,
      );
      pets = [...pets, saved];
    }

    await _repository.savePets(pets);
    notifyListeners();
    return saved;
  }

  Future<void> removePet(String petId) async {
    pets = pets.where((p) => p.id != petId).toList();
    await _repository.savePets(pets);
    notifyListeners();
  }
}
