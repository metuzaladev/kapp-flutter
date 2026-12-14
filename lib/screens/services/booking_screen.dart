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
import '../../widgets/inputs.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Figma "Booking / Select Time": choose the offer, day and time.
class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, required this.serviceId, this.offerIndex = 0});

  final String serviceId;
  final int offerIndex;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  static const _hours = [10, 13, 16];

  late int _offer = widget.offerIndex;
  late DateTime _day = _firstFreeDay();
  int _hour = 13;
  final _note = TextEditingController();

  /// The demo provider has free times from the day after tomorrow on.
  static DateTime _firstFreeDay() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 2);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_note.text.isEmpty) _note.text = context.t('booking.defaultNote');
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDay() async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(now.year, now.month, now.day + 1),
      lastDate: now.add(const Duration(days: 90)),
    );
    if (day != null) setState(() => _day = day);
  }

  void _confirm() {
    final app = context.read<AppState>();
    final service = app.service(widget.serviceId);
    final booking = app.book(
      serviceId: service.id,
      offer: service.offers[_offer],
      time: DateTime(_day.year, _day.month, _day.day, _hour),
      note: _note.text.trim(),
    );
    context.pushReplacement(Routes.bookingConfirmed(booking.id));
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final service = app.service(widget.serviceId);
    final offer = service.offers[_offer % service.offers.length];
    final dog = app.myDog;
    return KappScreen(
      title: context.t('booking.title'),
      subtitle: context.t('booking.subtitle', {'service': service.name}),
      children: [
        ListRow(
          photo: dog.photo,
          title: dog.name,
          subtitle: '${offer.name} · ${offer.minutes} min',
          // A tap switches to the provider's next offer.
          onTap: () => setState(() => _offer = (_offer + 1) % service.offers.length),
        ),
        ValueField(
          label: context.t('common.date'),
          value: context.format.weekdayDate(_day),
          icon: KappIcons.calendar,
          onTap: _pickDay,
        ),
        SegmentedPills(
          labels: [for (final hour in _hours) context.format.time(DateTime(_day.year, _day.month, _day.day, hour))],
          selected: _hours.indexOf(_hour),
          onSelected: (i) => setState(() => _hour = _hours[i]),
        ),
        KappTextField(label: context.t('booking.note'), controller: _note, maxLines: 3),
        InfoCard(
          title: context.t('booking.price', {'price': context.format.price(offer.price)}),
          body: context.t('booking.priceNote'),
        ),
      ],
      bottom: KappButton(label: context.t('booking.confirm'), onPressed: _confirm),
    );
  }
}
