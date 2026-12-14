import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../theme/colors.dart';
import '../../theme/text_styles.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/screen.dart';

/// Figma "Empty State / Meetups": shown when there are no shared walks with friends yet.
class MeetupsEmptyScreen extends StatelessWidget {
  const MeetupsEmptyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return KappScreen(
      title: context.t('meetups.title'),
      subtitle: context.t('meetups.subtitle'),
      children: [
        Photo(app.myDog.photo, height: 190, width: double.infinity, radius: 16, alignment: Photo.dogHead),
        Text(context.t('meetups.body'), style: KappText.body.copyWith(color: context.colors.muted)),
        KappButton(
          label: context.t('meetups.createFirst'),
          onPressed: () => context.push(Routes.planVisit(app.nearestPark.id)),
        ),
        KappButton(
          label: context.t('meetups.seeNearby'),
          style: ButtonStyleKind.secondary,
          onPressed: () => context.push(Routes.parkList),
        ),
      ],
    );
  }
}
