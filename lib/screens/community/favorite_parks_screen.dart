import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../l10n/format.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/park_card.dart';
import '../../widgets/screen.dart';

/// Figma "Saved / Favorite Parks".
class FavoriteParksScreen extends StatelessWidget {
  const FavoriteParksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final parks = app.favoriteParks;
    return KappScreen(
      title: context.t('favorites.title'),
      subtitle: context.t('favorites.subtitle'),
      children: [
        if (parks.isEmpty) InfoCard(title: context.t('favorites.emptyTitle'), body: context.t('favorites.emptyBody')),
        for (final park in parks)
          ParkCard(park: park, caption: _caption(context, park), onTap: () => context.push(Routes.park(park.id))),
        KappButton(label: context.t('favorites.discoverMore'), onPressed: () => context.push(Routes.parkList)),
      ],
    );
  }

  /// "6 koera praegu · järgmine plaan täna" when a visit is planned there today, otherwise the distance.
  String _caption(BuildContext context, Park park) {
    final app = context.watch<AppState>();
    final dogs = app.visitorsOf(park.id).length;
    final plannedToday = app.nextPlannedVisit?.parkId == park.id;
    return [
      dogs == 0 ? context.t('park.quietNow') : context.plural('park.dogsNow', dogs),
      plannedToday ? context.t('favorites.planToday') : context.format.km(park.distanceKm),
    ].join(' · ');
  }
}
