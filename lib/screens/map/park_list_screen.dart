import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../widgets/chips.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/park_card.dart';
import '../../widgets/screen.dart';

/// The three ways to sort the park list.
enum ParkListMode { nearby, active, favorites }

/// Figma "Explore / Park List": parks around the user as cards.
class ParkListScreen extends StatefulWidget {
  const ParkListScreen({super.key});

  @override
  State<ParkListScreen> createState() => _ParkListScreenState();
}

class _ParkListScreenState extends State<ParkListScreen> {
  ParkListMode _mode = ParkListMode.nearby;

  List<Park> _parks(BuildContext context) {
    final app = context.watch<AppState>();
    return switch (_mode) {
      ParkListMode.nearby => app.filteredParks,
      ParkListMode.active => [...app.parks]..sort((a, b) => app.visitorsOf(b.id).length - app.visitorsOf(a.id).length),
      ParkListMode.favorites => app.favoriteParks,
    };
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final parks = _parks(context);
    return KappScreen(
      title: context.t('parkList.title'),
      subtitle: context.plural('parkList.subtitle', app.parks.length + app.places.length),
      children: [
        ChipRow(
          padding: 0,
          children: [
            for (final mode in ParkListMode.values)
              KappChip(
                label: context.t('parkList.${mode.name}'),
                icon: switch (mode) {
                  ParkListMode.nearby => KappIcons.navigation,
                  ParkListMode.active => KappIcons.dog,
                  ParkListMode.favorites => KappIcons.heart,
                },
                selected: _mode == mode,
                onTap: () => setState(() => _mode = mode),
              ),
          ],
        ),
        for (final park in parks) ParkCard(park: park, onTap: () => context.push(Routes.park(park.id))),
      ],
    );
  }
}
