import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../l10n/describe.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../theme/colors.dart';
import '../../theme/text_styles.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/chips.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Icon shown next to a character trait.
String traitIcon(DogTrait trait) => switch (trait) {
  DogTrait.friendly => KappIcons.heart,
  DogTrait.playful => KappIcons.sparkles,
  DogTrait.shy => KappIcons.shield,
  DogTrait.calm => KappIcons.trees,
  DogTrait.energetic => KappIcons.flame,
  DogTrait.social => KappIcons.users,
};

/// Figma "Dog / Profile": photo, character and links to health and photos.
class DogProfileScreen extends StatelessWidget {
  const DogProfileScreen({super.key, required this.dogId});

  final String dogId;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dog = context.watch<AppState>().dog(dogId);
    return KappScreen(
      title: dog.name,
      subtitle: [breedName(context, dog), context.t('dogs.sex.${dog.sex.name}'), dogAge(context, dog)].join(' · '),
      children: [
        Photo(dog.photo, height: 190, width: double.infinity, radius: 16, alignment: Photo.dogHead),
        if (dog.traits.isNotEmpty) TraitChips(traits: dog.traits),
        if (dog.tagline.isNotEmpty) Text(dog.tagline, style: KappText.heading),
        if (dog.bio.isNotEmpty) Text(dog.bio, style: KappText.body.copyWith(color: c.muted)),
        ListRow(
          icon: KappIcons.stethoscope,
          title: context.t('dogProfile.health'),
          subtitle: context.t('dogProfile.healthSubtitle'),
          onTap: () => context.push(Routes.dogHealth(dog.id)),
        ),
        ListRow(
          icon: KappIcons.image,
          title: context.t('dogProfile.photos'),
          subtitle: context.t('dogProfile.photosSubtitle'),
          onTap: () => context.push(Routes.dogPhotos(dog.id)),
        ),
        KappButton(
          label: context.t('dogProfile.edit'),
          style: ButtonStyleKind.secondary,
          onPressed: () => context.push(Routes.editDog(dog.id)),
        ),
      ],
    );
  }
}

/// Character traits as chips; the first one is highlighted like in Figma.
class TraitChips extends StatelessWidget {
  const TraitChips({super.key, required this.traits});

  final List<DogTrait> traits;

  @override
  Widget build(BuildContext context) {
    return ChipRow(
      padding: 0,
      children: [
        for (var i = 0; i < traits.length; i++)
          KappChip(label: context.t('traits.${traits[i].name}'), icon: traitIcon(traits[i]), selected: i == 0),
      ],
    );
  }
}
