import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../l10n/format.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/text_styles.dart';
import '../../widgets/badges.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/chips.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/map.dart';
import '../../widgets/screen.dart';
import '../home/home_screen.dart';

/// Figma "Explore / Map Provider": a place on the map with a sheet below.
///
/// For a service (Käpakoda) the sheet shows free times and booking, like in Figma. Other
/// places (cafés, beaches, trails) show who recommended them.
class PlaceScreen extends StatefulWidget {
  const PlaceScreen({super.key, required this.placeId});

  final String placeId;

  @override
  State<PlaceScreen> createState() => _PlaceScreenState();
}

class _PlaceScreenState extends State<PlaceScreen> {
  int _slot = 0;

  /// Free times shown for a service: today 16.00 and 17.30, tomorrow 10.00.
  List<DateTime> get _slots {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return [
      today.add(const Duration(hours: 16)),
      today.add(const Duration(hours: 17, minutes: 30)),
      today.add(const Duration(days: 1, hours: 10)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = context.watch<AppState>();
    final place = app.place(widget.placeId);
    final service = app.services.where((s) => s.id == place.id).firstOrNull;
    final screenHeight = MediaQuery.sizeOf(context).height;
    return Scaffold(
      body: Stack(
        children: [
          SizedBox(
            height: screenHeight * 0.6,
            child: KappMap(
              center: place.location,
              zoom: 15,
              markers: [
                placeMarker(
                  point: place.location,
                  pin: PlacePin(category: place.category),
                ),
              ],
            ),
          ),
          Positioned(
            top: MediaQuery.paddingOf(context).top + KappSpace.s8,
            left: KappSpace.screen,
            child: KappBackButton(onPressed: () => context.canPop() ? context.pop() : context.go(Routes.map)),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            // The sheet never grows over the back button. In landscape it is not tall enough for
            // everything, so its content scrolls.
            child: Container(
              constraints: BoxConstraints(maxHeight: screenHeight - MediaQuery.paddingOf(context).top - 72),
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                KappSpace.screen,
                10,
                KappSpace.screen,
                MediaQuery.paddingOf(context).bottom + KappSpace.s16,
              ),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: KappRadius.sheet,
                boxShadow: [BoxShadow(color: c.shadow, offset: const Offset(0, -4), blurRadius: 24)],
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: spaced([
                    const SheetHandle(),
                    _PlaceHeader(place: place, service: service),
                    if (service != null) ..._serviceContent(context, service) else ..._placeContent(context, place),
                  ], KappSpace.s16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _serviceContent(BuildContext context, Service service) {
    final app = context.watch<AppState>();
    final slots = _slots;
    String slotLabel(DateTime t) =>
        context.t(t.day == DateTime.now().day ? 'place.todayAt' : 'place.tomorrowAt', {'time': context.format.time(t)});
    return [
      Text(context.t('place.freeTimes'), style: KappText.heading),
      SegmentedPills(
        labels: [for (final slot in slots) slotLabel(slot)],
        selected: _slot,
        onSelected: (i) => setState(() => _slot = i),
      ),
      InfoCard(
        title: context.plural('place.earnPaws', 20),
        body: context.t('place.earnBody', {'points': app.points, 'discount': service.discountPercent}),
      ),
      Row(
        children: [
          Expanded(
            child: KappButton(
              label: context.t('place.services'),
              style: ButtonStyleKind.secondary,
              onPressed: () => context.push(Routes.service(service.id)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: KappButton(
              label: context.t('place.bookAt', {'time': context.format.time(slots[_slot])}),
              onPressed: () => context.push(Routes.book(service.id)),
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _placeContent(BuildContext context, Place place) {
    final post = context.watch<AppState>().feed.where((p) => p.placeId == place.id).firstOrNull;
    return [
      if (post != null) InfoCard(title: context.t('place.communitySays'), body: post.text),
      KappButton(label: context.t('place.openCommunity'), onPressed: () => context.push(Routes.community)),
    ];
  }
}

class _PlaceHeader extends StatelessWidget {
  const _PlaceHeader({required this.place, required this.service});

  final Place place;
  final Service? service;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = service;
    final details = s != null
        ? context.t('place.serviceDetails', {
            'rating': context.format.rating(s.rating),
            'reviews': context.plural('park.reviewCount', s.reviewCount),
            'price': context.format.price(s.priceFrom),
          })
        : placeSummary(context, place);
    return Row(
      children: [
        Photo(place.photo, size: 64, radius: 16),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(place.name, style: KappText.title),
              const SizedBox(height: 2),
              Text(
                [
                  context.t(s != null ? 'services.kind.${s.kind.name}' : 'categories.${place.category.name}'),
                  place.district,
                  context.format.km(place.distanceKm),
                ].join(' · '),
                style: KappText.caption.copyWith(color: c.muted),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  if (s != null) ...[KappIcon(KappIcons.star, size: 14, color: c.text), const SizedBox(width: 4)],
                  Expanded(
                    child: Text(details, style: KappText.caption.copyWith(color: c.text)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
