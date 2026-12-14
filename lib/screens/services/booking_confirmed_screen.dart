import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../l10n/format.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../theme/colors.dart';
import '../../theme/text_styles.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Figma "Booking / Confirmed".
class BookingConfirmedScreen extends StatelessWidget {
  const BookingConfirmedScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = context.watch<AppState>();
    final booking = app.upcomingBookings.firstWhere((b) => b.id == bookingId);
    final service = app.service(booking.serviceId);
    final f = context.format;
    return KappScreen(
      title: context.t('bookingConfirmed.title'),
      subtitle: context.t('bookingConfirmed.subtitle'),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: KappIcon(KappIcons.check, size: 56, color: c.text),
        ),
        InfoCard(
          title: context.t('bookingConfirmed.dogTime', {'dog': app.dog(booking.dogId).name}),
          body:
              '${f.weekdayDate(booking.time)} · ${f.time(booking.time)}\n${service.name} · ${booking.offer.minutes} min',
        ),
        Text(context.t('bookingConfirmed.findInProfile'), style: KappText.body.copyWith(color: c.muted)),
        KappButton(label: context.t('bookingConfirmed.seeBookings'), onPressed: () => context.go(Routes.bookings)),
        KappButton(
          label: context.t('common.backHome'),
          style: ButtonStyleKind.secondary,
          onPressed: () => context.go(Routes.home),
        ),
      ],
    );
  }
}
