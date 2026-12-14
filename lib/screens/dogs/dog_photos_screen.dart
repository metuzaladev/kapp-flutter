import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/demo_data.dart';
import '../../l10n/translations.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/screen.dart';

/// Figma "Dog / Photos": the dog's photo album.
///
/// The demo app has no camera access; "Lisa foto" adds one of the sample photos.
class DogPhotosScreen extends StatelessWidget {
  const DogPhotosScreen({super.key, required this.dogId});

  final String dogId;

  static const _samples = [Photos.puppy, Photos.collie, Photos.luna, Photos.parkKarjamaa];

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final dog = app.dog(dogId);
    return KappScreen(
      title: context.t('photos.title', {'dog': dog.name}),
      subtitle: context.t('photos.subtitle'),
      children: [
        for (final photo in app.dogPhotos) Photo(photo, height: 200, width: double.infinity, radius: 16),
        KappButton(
          label: context.t('common.addPhoto'),
          style: ButtonStyleKind.secondary,
          onPressed: () {
            app.addDogPhoto(_samples[app.dogPhotos.length % _samples.length]);
            showDone(context, 'photos.added');
          },
        ),
      ],
    );
  }
}
