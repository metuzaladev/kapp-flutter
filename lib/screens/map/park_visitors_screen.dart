import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../l10n/describe.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../widgets/cards.dart';
import '../../widgets/chips.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Which visitors to show.
enum VisitorFilter { all, small, calm }

/// Figma "Park / Current Visitors": the dogs in the park right now.
class ParkVisitorsScreen extends StatefulWidget {
  const ParkVisitorsScreen({super.key, required this.parkId});

  final String parkId;

  @override
  State<ParkVisitorsScreen> createState() => _ParkVisitorsScreenState();
}

class _ParkVisitorsScreenState extends State<ParkVisitorsScreen> {
  VisitorFilter _filter = VisitorFilter.all;

  bool _matches(Dog dog) => switch (_filter) {
    VisitorFilter.all => true,
    VisitorFilter.small => dog.size == DogSize.small,
    VisitorFilter.calm => dog.traits.contains(DogTrait.calm) || dog.traits.contains(DogTrait.friendly),
  };

  /// The user's own dog opens its profile, other dogs open the owner's profile, where the
  /// user can send a friend request.
  void _open(BuildContext context, Dog dog) {
    context.push(dog.ownerId == null ? Routes.dog(dog.id) : Routes.friend(dog.ownerId!));
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final park = app.park(widget.parkId);
    final visitors = app.visitorsOf(park.id);
    return KappScreen(
      title: context.t('visitors.title'),
      subtitle: '${park.name} · ${context.plural('common.dogs', visitors.length)}',
      children: [
        ChipRow(
          padding: 0,
          children: [
            for (final filter in VisitorFilter.values)
              KappChip(
                label: context.t('visitors.filter.${filter.name}'),
                icon: switch (filter) {
                  VisitorFilter.all => KappIcons.layers,
                  VisitorFilter.small => KappIcons.dog,
                  VisitorFilter.calm => KappIcons.heart,
                },
                selected: _filter == filter,
                onTap: () => setState(() => _filter = filter),
              ),
          ],
        ),
        for (final dog in visitors.where(_matches))
          ListRow(
            photo: dog.photo,
            title: dog.name,
            subtitle: dogSummary(context, dog),
            onTap: () => _open(context, dog),
          ),
        InfoCard(title: context.t('visitors.firstMeetingTitle'), body: context.t('visitors.firstMeetingBody')),
      ],
    );
  }
}
