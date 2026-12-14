import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../l10n/format.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../theme/spacing.dart';
import '../../widgets/badges.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/inputs.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Figma "Visit / Plan": choose the park, day and time and tell friends.
class PlanVisitScreen extends StatefulWidget {
  const PlanVisitScreen({super.key, required this.parkId});

  final String parkId;

  @override
  State<PlanVisitScreen> createState() => _PlanVisitScreenState();
}

class _PlanVisitScreenState extends State<PlanVisitScreen> {
  late String _parkId = widget.parkId;
  late DateTime _start = _defaultStart();
  final _message = TextEditingController();
  bool _notifyFriends = true;

  /// Today at 17.00, or the next full hour when it is already later.
  static DateTime _defaultStart() {
    final now = DateTime.now();
    final fivePm = DateTime(now.year, now.month, now.day, 17);
    return now.isBefore(fivePm) ? fivePm : DateTime(now.year, now.month, now.day, now.hour + 1);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_message.text.isEmpty) _message.text = context.t('plan.defaultMessage');
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _pickPark() async {
    final parks = context.read<AppState>().parks;
    final chosen = await showKappSheet<String>(
      context,
      (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(KappSpace.screen),
          children: spaced([
            const SheetHandle(),
            for (final park in parks)
              ListRow(
                icon: KappIcons.mapPin,
                title: park.name,
                subtitle: park.district,
                onTap: () => Navigator.of(sheetContext).pop(park.id),
              ),
          ], KappSpace.s8),
        ),
      ),
    );
    if (chosen != null) setState(() => _parkId = chosen);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 60)),
    );
    if (day != null) setState(() => _start = DateTime(day.year, day.month, day.day, _start.hour, _start.minute));
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_start));
    if (time != null) setState(() => _start = DateTime(_start.year, _start.month, _start.day, time.hour, time.minute));
  }

  void _save() {
    final app = context.read<AppState>();
    app.planVisit(parkId: _parkId, dogId: app.myDog.id, start: _start, message: _message.text.trim());
    context.pushReplacement(Routes.visitPlanned);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final dog = app.myDog;
    final f = context.format;
    final now = DateTime.now();
    final isToday = _start.year == now.year && _start.month == now.month && _start.day == now.day;
    return KappScreen(
      title: context.t('plan.title'),
      subtitle: context.t('plan.subtitle'),
      children: [
        ListRow(
          icon: KappIcons.mapPin,
          title: app.park(_parkId).name,
          subtitle: context.t('plan.changePark'),
          onTap: _pickPark,
        ),
        ValueField(
          label: context.t('plan.date'),
          value: isToday ? context.t('plan.today', {'date': f.dayMonth(_start)}) : f.weekdayDate(_start),
          icon: KappIcons.calendar,
          onTap: _pickDate,
        ),
        ValueField(
          label: context.t('plan.time'),
          value: '${f.time(_start)} – ${f.time(_start.add(const Duration(hours: 1)))}',
          icon: KappIcons.clock,
          onTap: _pickTime,
        ),
        ListRow(photo: dog.photo, title: dog.name, subtitle: context.t('plan.dogComes')),
        KappTextField(label: context.t('plan.message'), controller: _message, maxLines: 3),
        ToggleRow(
          label: context.t('plan.notifyFriends'),
          value: _notifyFriends,
          onChanged: (value) => setState(() => _notifyFriends = value),
        ),
      ],
      bottom: KappButton(label: context.t('park.planVisit'), onPressed: _save),
    );
  }
}
