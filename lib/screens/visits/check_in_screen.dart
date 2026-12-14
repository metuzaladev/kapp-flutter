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

/// Figma "Visit / Check In": mark the dog present in the park for 60 minutes.
class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key, required this.parkId});

  final String parkId;

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  VisitMood _mood = VisitMood.play;
  bool _visible = true;
  int _dogIndex = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = context.watch<AppState>();
    final park = app.park(widget.parkId);
    final dogs = app.myDogs;
    final dog = dogs[_dogIndex % dogs.length];
    return KappScreen(
      title: context.t('checkIn.title'),
      subtitle: park.name,
      children: [
        Photo(park.photo, height: 150, width: double.infinity, radius: 16),
        Text(context.t('checkIn.whoCame'), style: KappText.heading),
        ListRow(
          photo: dog.photo,
          title: dog.name,
          subtitle: context.t('checkIn.selectedDog', {'breed': breedName(context, dog)}),
          // With several dogs a tap switches to the next one.
          onTap: dogs.length > 1 ? () => setState(() => _dogIndex++) : null,
        ),
        ChipRow(
          padding: 0,
          children: [
            for (final mood in VisitMood.values)
              KappChip(
                label: context.t('checkIn.mood.${mood.name}'),
                icon: switch (mood) {
                  VisitMood.play => KappIcons.navigation,
                  VisitMood.calm => KappIcons.heart,
                  VisitMood.meet => KappIcons.users,
                },
                selected: _mood == mood,
                onTap: () => setState(() => _mood = mood),
              ),
          ],
        ),
        ToggleRow(
          label: context.t('checkIn.showUs'),
          value: _visible,
          onChanged: (value) => setState(() => _visible = value),
        ),
        Text(context.t('checkIn.expires'), style: KappText.caption.copyWith(color: c.muted)),
      ],
      bottom: KappButton(
        label: context.t('checkIn.submit'),
        onPressed: () {
          context.read<AppState>().checkIn(park.id, dog.id);
          context.pushReplacement(Routes.activeVisit);
        },
      ),
    );
  }
}
