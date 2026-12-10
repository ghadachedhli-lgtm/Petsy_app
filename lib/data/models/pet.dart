class Pet {
  final String id;
  final String name;
  final String species;
  final String? breed;

  const Pet({
    required this.id,
    required this.name,
    required this.species,
    this.breed,
  });

  String get displayLabel => '$name · $species';

  Pet copyWith({
    String? id,
    String? name,
    String? species,
    String? breed,
  }) =>
      Pet(
        id: id ?? this.id,
        name: name ?? this.name,
        species: species ?? this.species,
        breed: breed ?? this.breed,
      );
}

const mockPets = [
  Pet(id: 'pet-1', name: 'Luna', species: 'Cat', breed: 'British Shorthair'),
  Pet(id: 'pet-2', name: 'Max', species: 'Dog', breed: 'Golden Retriever'),
  Pet(id: 'pet-3', name: 'Milo', species: 'Dog', breed: 'French Bulldog'),
];
