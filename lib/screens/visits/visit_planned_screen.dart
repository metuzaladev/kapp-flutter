import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../l10n/format.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../theme/colors.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';
import 'visit_history_screen.dart';

/// Figma "Visit / Planned": confirmation of the next planned walk.
class VisitPlannedScreen extends StatelessWidget {
  const VisitPlannedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final visit = app.nextPlannedVisit;
    final friends = app.friends.map((p) => app.dog(p.dogId).name).toList();
    return KappScreen(
      title: context.t('planned.title'),
      subtitle: context.t('planned.subtitle'),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: KappIcon(KappIcons.calendar, size: 48, color: context.colors.text),
        ),
        if (visit != null)
          InfoCard(
            title: '${visitDay(context, visit.start)} ${context.format.timeRange(visit.start, visit.end)}',
            body:
                '${app.park(visit.parkId).name}\n${context.t('planned.dogWaits', {'dog': app.dog(visit.dogId).name})}',
          ),
        ListRow(
          icon: KappIcons.users,
          title: context.t('planned.inviteFriends'),
          subtitle: context.t('planned.friendsList', {'names': friends.take(2).join(', ')}),
          // `go`, not `push`: a tab screen cannot be pushed on top of a full-screen route
          // (go_router would put the tab bar's shell on the stack twice).
          onTap: () => context.go(Routes.friends),
        ),
        KappButton(label: context.t('common.backHome'), onPressed: () => context.go(Routes.home)),
        KappButton(
          label: context.t('planned.change'),
          style: ButtonStyleKind.secondary,
          onPressed: () => context.pushReplacement(Routes.planVisit(visit?.parkId ?? app.nearestPark.id)),
        ),
      ],
    );
  }
}
