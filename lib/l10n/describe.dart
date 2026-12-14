import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import 'translations.dart';

// Short descriptions of dogs and people that several screens share.

/// "Cardigan corgi" for the key `cardiganCorgi`; a breed typed in by the user stays as it is.
String breedName(BuildContext context, Dog dog) {
  final key = 'breeds.${dog.breed}';
  return context.translations.has(key) ? context.t(key) : dog.breed;
}

/// "5 kuud", or "2 a" ([short]) / "2 aastat".
String dogAge(BuildContext context, Dog dog, {bool short = true}) {
  final now = DateTime.now();
  final months = (now.year - dog.birthDate.year) * 12 + now.month - dog.birthDate.month;
  if (months < 12) return context.plural('dogs.ageMonths', months < 1 ? 1 : months);
  return context.plural(short ? 'dogs.ageYearsShort' : 'dogs.ageYears', months ~/ 12);
}

/// "Cardigan corgi · 5 kuud · mänguhimuline" (visitor list) or "Cardigan corgi · 5 kuud · 12 kg".
String dogSummary(BuildContext context, Dog dog, {bool withWeight = false}) {
  return [
    breedName(context, dog),
    dogAge(context, dog),
    if (withWeight && dog.weightKg != null) '${dog.weightKg!.round()} kg',
    if (!withWeight && dog.traits.isNotEmpty) context.t('traitsLower.${dog.traits.first.name}'),
  ].join(' · ');
}

/// "Mari ja Luna" — a person together with their dog.
String personAndDog(BuildContext context, Person person) {
  final dog = context.watch<AppState>().dog(person.dogId);
  return context.t('common.ownerAndDog', {'owner': person.name, 'dog': dog.name});
}
