import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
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

/// The three sections of a park page.
enum ParkSection { overview, visitors, reviews }

/// Figma "Park / Overview": the park on the map with a sheet that can be pulled up.
class ParkScreen extends StatelessWidget {
  const ParkScreen({super.key, required this.parkId});

  final String parkId;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = context.watch<AppState>();
    final park = app.park(parkId);
    final favorite = app.isFavorite(park.id);
    final visitors = app.visitorsOf(park.id);
    final screenHeight = MediaQuery.sizeOf(context).height;
    return Scaffold(
      body: Stack(
        children: [
          // The park in the upper part of the screen.
          SizedBox(
            height: screenHeight * 0.45,
            child: KappMap(
              center: park.location,
              zoom: 15,
              markers: [
                Marker(
                  point: park.location,
                  width: 92,
                  height: 92,
                  child: Container(
                    decoration: BoxDecoration(color: c.brand.withValues(alpha: 0.18), shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: const PlacePin(category: PlaceCategory.park),
                  ),
                ),
              ],
            ),
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.64,
            minChildSize: 0.64,
            maxChildSize: 0.94,
            builder: (context, scroll) => Container(
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: KappRadius.sheet,
                boxShadow: [BoxShadow(color: c.shadow, offset: const Offset(0, -4), blurRadius: 24)],
              ),
              child: ListView(
                controller: scroll,
                padding: EdgeInsets.fromLTRB(
                  KappSpace.screen,
                  10,
                  KappSpace.screen,
                  MediaQuery.paddingOf(context).bottom + KappSpace.s24,
                ),
                children: spaced([
                  const SheetHandle(),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(park.name, style: KappText.title.copyWith(fontSize: 24, height: 30 / 24)),
                            const SizedBox(height: 4),
                            Text(
                              '${context.format.km(park.distanceKm)} · ${park.district}, Tallinn',
                              style: KappText.body.copyWith(color: c.muted),
                            ),
                          ],
                        ),
                      ),
                      _SquareButton(
                        icon: favorite ? KappIcons.heartFilled : KappIcons.heart,
                        label: context.t(favorite ? 'park.removeFavorite' : 'park.addFavorite'),
                        onTap: () => app.toggleFavorite(park.id),
                      ),
                      const SizedBox(width: 8),
                      _SquareButton(
                        icon: KappIcons.x,
                        label: MaterialLocalizations.of(context).closeButtonTooltip,
                        onTap: () => context.canPop() ? context.pop() : context.go(Routes.map),
                      ),
                    ],
                  ),
                  Photo(park.photo, height: 150, width: double.infinity, radius: 16),
                  ParkSectionChips(parkId: park.id, current: ParkSection.overview),
                  Text(
                    visitors.isEmpty
                        ? context.t('park.emptyNow')
                        : context.plural('park.dogsAndFriends', visitors.length),
                    style: KappText.heading,
                  ),
                  if (visitors.isNotEmpty)
                    ListRow(
                      photo: visitors.first.photo,
                      title: _visitorNames(context, visitors),
                      subtitle: context.t('park.seeWhoPlays'),
                      onTap: () => context.push(Routes.parkVisitors(park.id)),
                    ),
                  KappButton(
                    label: context.t('park.weAreHere'),
                    onPressed: () => context.push(Routes.checkIn(park.id)),
                  ),
                  KappButton(
                    label: context.t('park.planVisit'),
                    style: ButtonStyleKind.secondary,
                    onPressed: () => context.push(Routes.planVisit(park.id)),
                  ),
                  InfoCard(title: context.t('park.goodToKnow'), body: parkFeatures(context, park)),
                  GroupCard(
                    children: [
                      GroupRow(
                        label: context.t('park.alerts'),
                        subtitle: context.t(park.hasAlert ? 'park.alertToday' : 'park.noAlerts'),
                        onTap: () => context.push(Routes.reportIssue(park.id)),
                        trailing: KappIcon(KappIcons.chevronRight, size: 18, color: c.accent),
                      ),
                      GroupRow(
                        label: context.t('park.reviews'),
                        subtitle: context.t('park.ratingSummary', {
                          'rating': context.format.rating(park.rating),
                          'reviews': context.plural('park.reviewCount', park.reviewCount),
                        }),
                        onTap: () => context.push(Routes.parkReviews(park.id)),
                        trailing: KappIcon(KappIcons.chevronRight, size: 18, color: c.accent),
                      ),
                    ],
                  ),
                ], 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// "Freddy, Luna ja 4 sõpra"
  static String _visitorNames(BuildContext context, List<Dog> visitors) {
    final names = visitors.take(2).map((d) => d.name).toList();
    final others = visitors.length - names.length;
    if (others == 0) return context.listOf(names);
    return context.t('park.namesAndOthers', {
      'names': names.join(', '),
      'others': context.plural('park.friends', others),
    });
  }
}

/// "Aiaga piiratud · eraldi väike ala\nVesi · pingid · valgustus"
String parkFeatures(BuildContext context, Park park) {
  final first = [
    if (park.fenced) context.t('park.featureFenced'),
    if (park.smallDogArea) context.t('park.featureSmallDogArea'),
    if (park.seaside) context.t('park.featureSeaside'),
  ];
  final second = [
    if (park.water) context.t('park.featureWater'),
    if (park.swimming) context.t('park.featureSwimming'),
    if (park.benches) context.t('park.featureBenches'),
    if (park.lit) context.t('park.featureLit'),
  ];
  return [first.join(' · '), second.join(' · ')].where((line) => line.isNotEmpty).join('\n');
}

/// The chips "Ülevaade · Külastajad · Arvustused" that switch between the park pages.
class ParkSectionChips extends StatelessWidget {
  const ParkSectionChips({super.key, required this.parkId, required this.current});

  final String parkId;
  final ParkSection current;

  @override
  Widget build(BuildContext context) {
    String route(ParkSection s) => switch (s) {
      ParkSection.overview => Routes.park(parkId),
      ParkSection.visitors => Routes.parkVisitors(parkId),
      ParkSection.reviews => Routes.parkReviews(parkId),
    };
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (final section in ParkSection.values) ...[
            KappChip(
              label: context.t('park.section.${section.name}'),
              icon: switch (section) {
                ParkSection.overview => KappIcons.layers,
                ParkSection.visitors => KappIcons.users,
                ParkSection.reviews => KappIcons.star,
              },
              selected: section == current,
              onTap: section == current ? null : () => context.pushReplacement(route(section)),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

/// A 44 px tinted square button in the sheet header (favourite, close).
class _SquareButton extends StatelessWidget {
  const _SquareButton({required this.icon, required this.label, required this.onTap});

  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: c.soft, borderRadius: KappRadius.card),
          alignment: Alignment.center,
          child: KappIcon(icon, size: 22, color: c.accent),
        ),
      ),
    );
  }
}
