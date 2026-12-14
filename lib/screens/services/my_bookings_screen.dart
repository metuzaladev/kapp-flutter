import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../l10n/format.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/chips.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Figma "Bookings / My Bookings": upcoming and past appointments.
class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  bool _showPast = false;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final bookings = _showPast ? app.pastBookings : app.upcomingBookings;
    final f = context.format;
    return KappScreen(
      title: context.t('bookings.title'),
      subtitle: context.t('bookings.subtitle'),
      children: [
        SegmentedPills(
          labels: [context.t('bookings.upcoming'), context.t('bookings.past')],
          selected: _showPast ? 1 : 0,
          onSelected: (i) => setState(() => _showPast = i == 1),
        ),
        if (bookings.isEmpty) InfoCard(title: context.t('bookings.emptyTitle'), body: context.t('bookings.emptyBody')),
        for (final booking in bookings)
          ListRow(
            icon: KappIcons.calendar,
            title: '${app.service(booking.serviceId).name} · ${app.dog(booking.dogId).name}',
            subtitle: [
              f.dayMonth(booking.time),
              f.time(booking.time),
              context.t(_showPast ? 'bookings.done' : 'bookings.confirmed'),
            ].join(' · '),
            onTap: () => context.push(Routes.service(booking.serviceId)),
          ),
        KappButton(
          label: context.t('bookings.findNew'),
          style: ButtonStyleKind.secondary,
          onPressed: () => context.push(Routes.services),
        ),
      ],
    );
  }
}
