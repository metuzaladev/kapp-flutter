import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../l10n/format.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/screen.dart';

/// Figma "Visit / Active": the dog is marked present in the park.
class ActiveVisitScreen extends StatelessWidget {
  const ActiveVisitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final visit = app.activeVisit;
    if (visit == null) {
      // The visit has ended (for example on another screen): offer the way home.
      return KappScreen(
        title: context.t('activeVisit.endedTitle'),
        children: [KappButton(label: context.t('common.backHome'), onPressed: () => context.go(Routes.home))],
      );
    }
    final park = app.park(visit.parkId);
    final dog = app.dog(visit.dogId);
    final others = app.visitorsOf(park.id).length - 1;
    return KappScreen(
      title: context.t('activeVisit.title'),
      subtitle: context.t('activeVisit.subtitle', {'dog': dog.name, 'park': park.shortName}),
      children: [
        Photo(dog.photo, height: 220, width: double.infinity, radius: 16, alignment: Photo.dogHead),
        InfoCard(
          title: context.t('activeVisit.visibleUntil', {'time': context.format.time(visit.end)}),
          body: context.plural('activeVisit.othersInPark', others),
        ),
        KappButton(
          label: context.t('activeVisit.seePlaymates'),
          // `go`, not `push`: see VisitPlannedScreen.
          onPressed: () => context.go(Routes.parkVisitors(park.id)),
        ),
        KappButton(
          label: context.t('activeVisit.end'),
          style: ButtonStyleKind.secondary,
          onPressed: () {
            context.read<AppState>().endVisit();
            context.pushReplacement(Routes.addReview(park.id));
          },
        ),
      ],
    );
  }
}
