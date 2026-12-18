enum PetType { cat, dog, other }

class Pet {
  final String id;
  final String name;
  final PetType type;
  final String? speciesOther;
  final String? age;
  final String? notes;

  const Pet({
    required this.id,
    required this.name,
    required this.type,
    this.speciesOther,
    this.age,
    this.notes,
  });

  String get speciesLabel {
    switch (type) {
      case PetType.cat:
        return 'Cat';
      case PetType.dog:
        return 'Dog';
      case PetType.other:
        final custom = speciesOther?.trim() ?? '';
        return custom.isNotEmpty ? custom : 'Other';
    }
  }

  String get displayLabel => '$name · $speciesLabel';

  Pet copyWith({
    String? id,
    String? name,
    PetType? type,
    String? speciesOther,
    String? age,
    String? notes,
  }) => Pet(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    speciesOther: speciesOther ?? this.speciesOther,
    age: age ?? this.age,
    notes: notes ?? this.notes,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type.name,
    'speciesOther': speciesOther,
    'age': age,
    'notes': notes,
  };

  factory Pet.fromJson(Map<String, dynamic> json) => Pet(
    id: json['id'] as String,
    name: json['name'] as String,
    type: PetType.values.byName((json['type'] as String?) ?? PetType.dog.name),
    speciesOther: json['speciesOther'] as String?,
    age: json['age'] as String?,
    notes: json['notes'] as String?,
  );
}
