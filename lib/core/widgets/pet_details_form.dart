import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/pet.dart';
import '../../providers/pet_provider.dart';
import '../l10n/app_strings.dart';
import '../theme.dart';

class PetDetailsInput {
  final String? existingPetId;
  final String name;
  final PetType type;
  final String? speciesOther;
  final String? age;
  final String? notes;
  final bool saveForNextTime;

  const PetDetailsInput({
    this.existingPetId,
    required this.name,
    required this.type,
    this.speciesOther,
    this.age,
    this.notes,
    required this.saveForNextTime,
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

  bool get isValid {
    if (name.trim().isEmpty) return false;
    if (type == PetType.other &&
        (speciesOther == null || speciesOther!.trim().isEmpty)) {
      return false;
    }
    return true;
  }
}

class PetDetailsForm extends StatefulWidget {
  final ValueChanged<PetDetailsInput?> onChanged;

  const PetDetailsForm({super.key, required this.onChanged});

  @override
  State<PetDetailsForm> createState() => _PetDetailsFormState();
}

class _PetDetailsFormState extends State<PetDetailsForm> {
  final _nameCtrl = TextEditingController();
  final _otherSpeciesCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String? _selectedSavedPetId;
  PetType _type = PetType.cat;
  bool _saveForNextTime = true;
  bool _touchedName = false;
  bool _touchedOther = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final pets = context.read<PetProvider>().pets;
      if (pets.isNotEmpty) {
        _applySavedPet(pets.first);
      } else {
        _emit();
      }
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _otherSpeciesCtrl.dispose();
    _ageCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _applySavedPet(Pet pet) {
    setState(() {
      _selectedSavedPetId = pet.id;
      _nameCtrl.text = pet.name;
      _type = pet.type;
      _otherSpeciesCtrl.text = pet.speciesOther ?? '';
      _ageCtrl.text = pet.age ?? '';
      _notesCtrl.text = pet.notes ?? '';
    });
    _emit();
  }

  void _selectNewPet() {
    setState(() {
      _selectedSavedPetId = null;
      _nameCtrl.clear();
      _type = PetType.cat;
      _otherSpeciesCtrl.clear();
      _ageCtrl.clear();
      _notesCtrl.clear();
      _touchedName = false;
      _touchedOther = false;
    });
    _emit();
  }

  void _emit() {
    final input = PetDetailsInput(
      existingPetId: _selectedSavedPetId,
      name: _nameCtrl.text,
      type: _type,
      speciesOther: _otherSpeciesCtrl.text,
      age: _ageCtrl.text,
      notes: _notesCtrl.text,
      saveForNextTime: _saveForNextTime,
    );
    widget.onChanged(input.isValid ? input : null);
  }

  @override
  Widget build(BuildContext context) {
    final savedPets = context.watch<PetProvider>().pets;
    final nameError = _touchedName && _nameCtrl.text.trim().isEmpty
        ? 'Enter your pet name'
        : null;
    final otherError =
        _touchedOther &&
            _type == PetType.other &&
            _otherSpeciesCtrl.text.trim().isEmpty
        ? 'Enter species'
        : null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            AppStrings.petDetailsTitle,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          if (savedPets.isNotEmpty) ...[
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final pet in savedPets) ...[
                    ChoiceChip(
                      label: Text(pet.displayLabel),
                      selected: _selectedSavedPetId == pet.id,
                      selectedColor: AppColors.blue,
                      backgroundColor: AppColors.surfaceMuted,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _selectedSavedPetId == pet.id
                            ? Colors.white
                            : AppColors.ink,
                      ),
                      onSelected: (_) => _applySavedPet(pet),
                    ),
                    const SizedBox(width: 8),
                  ],
                  ChoiceChip(
                    label: const Text(AppStrings.newPetChip),
                    selected: _selectedSavedPetId == null,
                    selectedColor: AppColors.ink,
                    backgroundColor: AppColors.surfaceMuted,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _selectedSavedPetId == null
                          ? Colors.white
                          : AppColors.ink,
                    ),
                    onSelected: (_) => _selectNewPet(),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _nameCtrl,
            onChanged: (_) {
              if (!_touchedName) _touchedName = true;
              setState(() {});
              _emit();
            },
            decoration: InputDecoration(
              labelText: '${AppStrings.petNameLabel} *',
              errorText: nameError,
              filled: true,
              fillColor: AppColors.surfaceMuted,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            '${AppStrings.petTypeLabel} *',
            style: TextStyle(fontSize: 12, color: AppColors.inkSecondary),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              for (final t in PetType.values)
                ChoiceChip(
                  label: Text(
                    t == PetType.cat
                        ? 'Cat'
                        : (t == PetType.dog ? 'Dog' : 'Other'),
                  ),
                  selected: _type == t,
                  selectedColor: AppColors.ink,
                  backgroundColor: AppColors.surfaceMuted,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _type == t ? Colors.white : AppColors.ink,
                  ),
                  onSelected: (_) {
                    setState(() => _type = t);
                    _emit();
                  },
                ),
            ],
          ),
          if (_type == PetType.other) ...[
            const SizedBox(height: 10),
            TextField(
              controller: _otherSpeciesCtrl,
              onChanged: (_) {
                if (!_touchedOther) _touchedOther = true;
                setState(() {});
                _emit();
              },
              decoration: InputDecoration(
                labelText: '${AppStrings.petOtherSpeciesLabel} *',
                errorText: otherError,
                filled: true,
                fillColor: AppColors.surfaceMuted,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          TextField(
            controller: _ageCtrl,
            onChanged: (_) => _emit(),
            decoration: InputDecoration(
              labelText: AppStrings.petAgeLabel,
              filled: true,
              fillColor: AppColors.surfaceMuted,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _notesCtrl,
            maxLines: 2,
            onChanged: (_) => _emit(),
            decoration: InputDecoration(
              labelText: AppStrings.petNotesLabel,
              hintText: AppStrings.petNotesHint,
              filled: true,
              fillColor: AppColors.surfaceMuted,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 6),
          CheckboxListTile(
            value: _saveForNextTime,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: AppColors.blue,
            title: const Text(
              AppStrings.savePetForNextTime,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            onChanged: (v) {
              setState(() => _saveForNextTime = v ?? true);
              _emit();
            },
          ),
        ],
      ),
    );
  }
}
