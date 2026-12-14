import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/connection.dart';
import '../../data/demo_data.dart';
import '../../data/models.dart';
import '../../l10n/format.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/text_styles.dart';
import '../../widgets/badges.dart';
import '../../widgets/buttons.dart';
import '../../widgets/chips.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/map.dart';
import '../../widgets/park_card.dart';
import 'filters_sheet.dart';

/// The category chips above the map. `null` stands for "Kõik" (everything).
const _mapFilters = <PlaceCategory?>[
  null,
  PlaceCategory.park,
  PlaceCategory.cafe,
  PlaceCategory.service,
  PlaceCategory.beach,
  PlaceCategory.vet,
];

/// Figma "Explore / Map Full": the map tab.
///
/// Parks show the dogs that are there now; other places have a coloured pin. On top are the
/// search bar and category chips, at the bottom community tips, the list, "find me" and the
/// nearest park.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _map = MapController();
  PlaceCategory? _category;
  bool _offline = false;

  @override
  void initState() {
    super.initState();
    hasInternet().then((online) {
      if (mounted) setState(() => _offline = !online);
    });
  }

  bool _shows(PlaceCategory category) =>
      _category == null ||
      _category == category ||
      (_category == PlaceCategory.park && category == PlaceCategory.trail);

  List<Marker> _markers(BuildContext context) {
    final app = context.watch<AppState>();
    return [
      if (_shows(PlaceCategory.park))
        for (final park in app.parks)
          if (app.visitorsOf(park.id).isEmpty)
            placeMarker(
              point: park.location,
              pin: PlacePin(category: PlaceCategory.park, onTap: () => context.push(Routes.park(park.id))),
            )
          else
            Marker(
              point: park.location,
              width: DogPin.width,
              height: DogPin.height,
              child: DogPin(
                photos: app.visitorsOf(park.id).map((d) => d.photo).toList(),
                label: context.plural('common.dogs', app.visitorsOf(park.id).length),
                onTap: () => context.push(Routes.park(park.id)),
              ),
            ),
      for (final place in app.places.where((p) => _shows(p.category)))
        placeMarker(
          point: place.location,
          pin: PlacePin(category: place.category, onTap: () => context.push(Routes.place(place.id))),
          label: place.rating == null
              ? null
              : PinLabel(
                  text: place.name,
                  rating: context.format.rating(place.rating!),
                  onTap: () => context.push(Routes.place(place.id)),
                ),
        ),
      const Marker(point: userLocation, width: 64, height: 64, child: UserDot()),
    ];
  }

  /// The first view: the user with the parks and places close by, fitted into the part of
  /// the map that the search bar, the chips and the buttons at the bottom leave free.
  /// The right side leaves room for the pin labels.
  CameraFit _startView(BuildContext context) {
    final app = context.read<AppState>();
    final insets = MediaQuery.paddingOf(context);
    return CameraFit.coordinates(
      coordinates: [
        userLocation,
        for (final park in app.parks)
          if (park.distanceKm <= 1.2) park.location,
        for (final place in app.places)
          if (place.distanceKm <= 1.2) place.location,
      ],
      padding: EdgeInsets.fromLTRB(64, insets.top + 150, 140, insets.bottom + 220),
      maxZoom: 15,
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final nearest = app.nearestPark;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: KappMap(
              center: userLocation,
              fit: _startView(context),
              controller: _map,
              markers: _markers(context),
              showCredits: false,
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, KappSpace.s8, 12, KappSpace.s12),
                  child: MapSearchBar(
                    points: app.points,
                    filterCount: app.activeFilterCount,
                    onSearch: () => context.push(Routes.parkList),
                    onPoints: () => context.push(Routes.rewards),
                    onFilters: () => showFiltersSheet(context),
                  ),
                ),
                ChipRow(
                  padding: 12,
                  children: [
                    for (final category in _mapFilters)
                      KappChip(
                        label: context.t(category == null ? 'map.all' : 'map.filter.${category.name}'),
                        icon: category == null ? KappIcons.layers : categoryIcon(category),
                        selected: _category == category,
                        onTap: () => setState(() => _category = category),
                      ),
                  ],
                ),
                if (_offline) _OfflineBanner(onTap: () => context.push(Routes.offline)),
              ],
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: bottomInset + 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const MapCredits(),
                Row(
                  children: [
                    // Takes the space left by the two round buttons; on a narrow phone the
                    // label is shortened with "…" instead of overflowing.
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: _CommunityButton(onTap: () => context.push(Routes.community)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    KappRoundButton(
                      icon: KappIcons.list,
                      tooltip: context.t('map.list'),
                      onPressed: () => context.push(Routes.parkList),
                    ),
                    const SizedBox(width: 10),
                    KappRoundButton(
                      icon: KappIcons.navigation,
                      tooltip: context.t('map.findMe'),
                      onPressed: () => _map.move(userLocation, 14),
                    ),
                  ],
                ),
                const SizedBox(height: KappSpace.s12),
                NearestParkCard(
                  park: nearest,
                  onOpen: () => context.push(Routes.park(nearest.id)),
                  onCheckIn: () => context.push(Routes.checkIn(nearest.id)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "✦ Kogukonna soovitused" — opens the community feed.
class _CommunityButton extends StatelessWidget {
  const _CommunityButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 52,
          padding: const EdgeInsets.fromLTRB(14, 0, 18, 0),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: KappRadius.round,
            boxShadow: [BoxShadow(color: c.shadow, offset: const Offset(0, 6), blurRadius: 20)],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              KappIcon(KappIcons.sparkles, size: 20, color: c.accent),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  context.t('map.communityTips'),
                  style: KappText.label.copyWith(color: c.accent),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, KappSpace.s12, 12, 0),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(KappSpace.s12),
          decoration: BoxDecoration(color: c.dangerSoft, borderRadius: KappRadius.card),
          child: Row(
            children: [
              KappIcon(KappIcons.triangleAlert, size: 20, color: c.danger),
              const SizedBox(width: 8),
              Expanded(
                child: Text(context.t('offline.banner'), style: KappText.label.copyWith(color: c.danger)),
              ),
              KappIcon(KappIcons.chevronRight, size: 18, color: c.danger),
            ],
          ),
        ),
      ),
    );
  }
}
