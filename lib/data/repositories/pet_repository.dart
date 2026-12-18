import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/pet.dart';

abstract class PetRepository {
  Future<List<Pet>> getPets();
  Future<void> savePets(List<Pet> pets);
}

class LocalPetRepository implements PetRepository {
  static const _storageKey = 'petsy_pets_v2';

  @override
  Future<List<Pet>> getPets() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Pet.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> savePets(List<Pet> pets) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(pets.map((p) => p.toJson()).toList()),
    );
  }
}
