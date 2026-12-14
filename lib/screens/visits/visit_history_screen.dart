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
import '../../widgets/chips.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Which visits to show in the history.
enum VisitFilter { all, planned, done }

/// Figma "Visits / History": planned and past walks.
class VisitHistoryScreen extends StatefulWidget {
  const VisitHistoryScreen({super.key});

  @override
  State<VisitHistoryScreen> createState() => _VisitHistoryScreenState();
}

class _VisitHistoryScreenState extends State<VisitHistoryScreen> {
  VisitFilter _filter = VisitFilter.all;

  bool _matches(Visit v) => switch (_filter) {
    VisitFilter.all => true,
    VisitFilter.planned => v.status == VisitStatus.planned,
    VisitFilter.done => v.status != VisitStatus.planned,
  };

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final visits = app.visits.where(_matches).toList();
    return KappScreen(
      title: context.t('visits.title'),
      subtitle: context.t('visits.subtitle'),
      children: [
        ChipRow(
          padding: 0,
          children: [
            for (final filter in VisitFilter.values)
              KappChip(
                label: context.t('visits.filter.${filter.name}'),
                icon: switch (filter) {
                  VisitFilter.all => KappIcons.layers,
                  VisitFilter.planned => KappIcons.calendar,
                  VisitFilter.done => KappIcons.check,
                },
                selected: _filter == filter,
                onTap: () => setState(() => _filter = filter),
              ),
          ],
        ),
        if (visits.isEmpty) InfoCard(title: context.t('visits.emptyTitle'), body: context.t('visits.emptyBody')),
        for (final visit in visits)
          ListRow(
            icon: KappIcons.mapPin,
            title: app.park(visit.parkId).name,
            subtitle: visitSummary(context, visit),
            onTap: () => context.push(Routes.park(visit.parkId)),
          ),
        KappButton(
          label: context.t('visits.planNew'),
          onPressed: () => context.push(Routes.planVisit(app.nearestPark.id)),
        ),
      ],
    );
  }
}

/// "Täna" for today, otherwise a short date like "28. sept".
String visitDay(BuildContext context, DateTime day) {
  final now = DateTime.now();
  final today = day.year == now.year && day.month == now.month && day.day == now.day;
  return today ? context.t('visits.today') : context.format.shortDate(day);
}

/// "Täna · 17.00–18.00 · planeeritud" or "28. sept · 45 min · väga hea".
String visitSummary(BuildContext context, Visit visit) {
  final minutes = visit.duration.inMinutes;
  return [
    visitDay(context, visit.start),
    if (visit.status == VisitStatus.planned) ...[
      context.format.timeRange(visit.start, visit.end),
      context.t('visits.planned'),
    ] else ...[
      minutes >= 60 && minutes % 60 == 0
          ? context.plural('visits.hours', minutes ~/ 60)
          : context.plural('visits.minutes', minutes),
      if (visit.status == VisitStatus.active) context.t('visits.active'),
      if (visit.rating != null) context.t('visits.rating.${visit.rating!.name}'),
    ],
  ].join(' · ');
}
