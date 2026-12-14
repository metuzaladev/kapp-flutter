import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../l10n/describe.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../widgets/cards.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Figma "Dogs / My Dogs": the user's dogs and a way to add one more.
class MyDogsScreen extends StatelessWidget {
  const MyDogsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dogs = context.watch<AppState>().myDogs;
    return KappScreen(
      title: context.t('myDogs.title'),
      subtitle: context.t('myDogs.subtitle'),
      children: [
        Photo(dogs.first.photo, height: 190, width: double.infinity, radius: 16, alignment: Photo.dogHead),
        for (final dog in dogs)
          ListRow(
            photo: dog.photo,
            title: dog.name,
            subtitle: dogSummary(context, dog, withWeight: true),
            onTap: () => context.push(Routes.dog(dog.id)),
          ),
        ListRow(
          icon: KappIcons.plus,
          title: context.t('myDogs.add'),
          subtitle: context.t('myDogs.addBody'),
          onTap: () => context.push(Routes.newDog),
        ),
        InfoCard(title: context.t('myDogs.introTitle'), body: context.t('myDogs.introBody')),
      ],
    );
  }
}
