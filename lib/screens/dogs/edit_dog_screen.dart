import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/demo_data.dart';
import '../../data/models.dart';
import '../../l10n/describe.dart';
import '../../l10n/translations.dart';
import '../../widgets/buttons.dart';
import '../../widgets/chips.dart';
import '../../widgets/inputs.dart';
import '../../widgets/screen.dart';

/// Figma "Dog / Edit Profile". With the id "new" the same screen adds a new dog.
class EditDogScreen extends StatefulWidget {
  const EditDogScreen({super.key, required this.dogId});

  final String dogId;

  @override
  State<EditDogScreen> createState() => _EditDogScreenState();
}

class _EditDogScreenState extends State<EditDogScreen> {
  final _name = TextEditingController();
  final _breed = TextEditingController();
  final _weight = TextEditingController();
  final _bio = TextEditingController();
  DateTime? _birthDate;
  Sex _sex = Sex.male;
  Dog? _dog;

  bool get _isNew => widget.dogId == 'new';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isNew || _dog != null) return;
    // Fill the form once with the current data.
    final dog = context.read<AppState>().dog(widget.dogId);
    _dog = dog;
    _name.text = dog.name;
    _breed.text = breedName(context, dog);
    _weight.text = dog.weightKg == null ? '' : '${dog.weightKg!.round()} kg';
    _bio.text = dog.bio;
    _birthDate = dog.birthDate;
    _sex = dog.sex;
  }

  @override
  void dispose() {
    for (final c in [_name, _breed, _weight, _bio]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) return showDone(context, 'editDog.nameNeeded');
    final weight = double.tryParse(_weight.text.replaceAll(RegExp(r'[^0-9.,]'), '').replaceAll(',', '.'));
    final existing = _dog;
    // Keep the breed key when the text was not changed, so it stays translated.
    final breed = existing != null && _breed.text == breedName(context, existing) ? existing.breed : _breed.text.trim();
    final dog = existing == null
        ? Dog(
            id: 'dog${DateTime.now().millisecondsSinceEpoch}',
            name: name,
            breed: breed,
            sex: _sex,
            birthDate: _birthDate ?? DateTime.now(),
            photo: Photos.puppy,
            size: DogSize.small,
            weightKg: weight,
            bio: _bio.text.trim(),
          )
        : existing.copyWith(
            name: name,
            breed: breed,
            sex: _sex,
            birthDate: _birthDate,
            weightKg: weight,
            bio: _bio.text.trim(),
          );
    context.read<AppState>().saveDog(dog);
    showDone(context, 'editDog.saved');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return KappScreen(
      title: context.t('editDog.title'),
      subtitle: context.t('editDog.subtitle'),
      children: [
        KappTextField(label: context.t('editDog.name'), controller: _name),
        KappTextField(label: context.t('editDog.breed'), controller: _breed),
        DateField(
          label: context.t('editDog.birthDate'),
          value: _birthDate,
          onChanged: (date) => setState(() => _birthDate = date),
        ),
        SegmentedPills(
          labels: [context.t('dogs.sex.male'), context.t('dogs.sex.female')],
          selected: _sex == Sex.male ? 0 : 1,
          onSelected: (i) => setState(() => _sex = i == 0 ? Sex.male : Sex.female),
        ),
        KappTextField(label: context.t('editDog.weight'), controller: _weight, keyboardType: TextInputType.number),
        KappTextField(
          label: context.t('editDog.character'),
          hint: context.t('editDog.characterHint'),
          controller: _bio,
          maxLines: 4,
        ),
      ],
      bottom: KappButton(label: context.t('editDog.save'), onPressed: _save),
    );
  }
}
