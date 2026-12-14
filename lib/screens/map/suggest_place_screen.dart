import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';

import '../../data/demo_data.dart';
import '../../data/models.dart';
import '../../l10n/translations.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/text_styles.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/chips.dart';
import '../../widgets/inputs.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Categories offered when suggesting a place ("Pood" is shown as a service).
const _categories = [PlaceCategory.cafe, PlaceCategory.park, PlaceCategory.beach, PlaceCategory.service];
const _amenities = [Amenity.dogsInside, Amenity.waterBowl, Amenity.terrace, Amenity.dogTreat, Amenity.fenced];

/// Figma "Explore / Suggest Place": recommend a dog-friendly place to the community.
class SuggestPlaceScreen extends StatefulWidget {
  const SuggestPlaceScreen({super.key});

  @override
  State<SuggestPlaceScreen> createState() => _SuggestPlaceScreenState();
}

class _SuggestPlaceScreenState extends State<SuggestPlaceScreen> {
  final _name = TextEditingController(text: 'Kohvik Kalamaja Kiri');
  final _address = TextEditingController(text: 'Kotzebue 9, Kalamaja');
  final _photos = [Photos.cafeSign, Photos.puppy];
  PlaceCategory _category = PlaceCategory.cafe;
  final _chosen = {Amenity.dogsInside, Amenity.waterBowl, Amenity.dogTreat};

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    super.dispose();
  }

  void _post() {
    if (_name.text.trim().isEmpty) return showDone(context, 'suggest.nameNeeded');
    // Paws are added only after the community has confirmed the place, so only the
    // suggestion itself is stored.
    context.read<AppState>().sendReport(kind: 'place', about: _name.text.trim(), text: _address.text);
    showDone(context, 'suggest.sent');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return KappScreen(
      title: context.t('suggest.title'),
      subtitle: context.t('suggest.subtitle'),
      children: [
        Row(
          children: [
            for (final photo in _photos) ...[
              Expanded(child: AspectRatio(aspectRatio: 1, child: Photo(photo, radius: 16))),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: AspectRatio(
                aspectRatio: 1,
                child: _AddPhotoTile(onTap: () => setState(() => _photos.add(Photos.dogsRunning))),
              ),
            ),
          ],
        ),
        KappTextField(label: context.t('suggest.name'), controller: _name),
        KappTextField(label: context.t('suggest.location'), controller: _address),
        Text(context.t('suggest.category'), style: KappText.heading),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final category in _categories)
              KappChip(
                label: context.t('suggest.categories.${category.name}'),
                icon: switch (category) {
                  PlaceCategory.cafe => KappIcons.coffee,
                  PlaceCategory.beach => KappIcons.waves,
                  PlaceCategory.service => KappIcons.store,
                  _ => KappIcons.trees,
                },
                selected: _category == category,
                onTap: () => setState(() => _category = category),
              ),
          ],
        ),
        Text(context.t('suggest.whatMakesItFriendly'), style: KappText.heading),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final amenity in _amenities)
              KappChip(
                label: context.t('amenities.${amenity.name}'),
                icon: _chosen.contains(amenity) ? KappIcons.check : KappIcons.plus,
                selected: _chosen.contains(amenity),
                onTap: () => setState(() => _chosen.contains(amenity) ? _chosen.remove(amenity) : _chosen.add(amenity)),
              ),
          ],
        ),
        InfoCard(
          title: context.plural('suggest.earn', 15),
          body: context.t('suggest.earnBody'),
          icon: KappIcons.pawPrint,
        ),
        KappButton(label: context.t('suggest.post'), onPressed: _post),
        Text(context.t('suggest.reviewNote'), style: KappText.caption.copyWith(color: c.muted)),
      ],
    );
  }
}

class _AddPhotoTile extends StatelessWidget {
  const _AddPhotoTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: KappRadius.card,
            border: Border.all(color: c.border, width: 1.5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              KappIcon(KappIcons.camera, size: 24, color: c.accent),
              const SizedBox(height: 6),
              Text(context.t('common.addPhoto'), style: KappText.caption.copyWith(color: c.muted)),
            ],
          ),
        ),
      ),
    );
  }
}
