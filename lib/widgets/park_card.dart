import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../l10n/format.dart';
import '../l10n/translations.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/text_styles.dart';
import 'buttons.dart';
import 'cards.dart';
import 'kapp_icon.dart';

/// Figma "Park Card": photo with a feature tag and a favourite button, name, rating,
/// distance with the number of dogs, and friends who are in the park.
class ParkCard extends StatelessWidget {
  const ParkCard({super.key, required this.park, required this.onTap, this.caption});

  final Park park;
  final VoidCallback onTap;

  /// Replaces the default "1,2 km · 6 koera praegu" line.
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = context.watch<AppState>();
    final favorite = app.isFavorite(park.id);
    final visitors = app.visitorsOf(park.id);
    return KappCard(
      onTap: onTap,
      padding: const EdgeInsets.all(KappSpace.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 140,
            child: Stack(
              children: [
                Positioned.fill(child: Photo(park.photo, radius: 12)),
                Positioned(left: 10, top: 10, child: ParkTag(park: park)),
                // The heart is a 34 px circle, but the tap area around it is 48 × 48.
                Positioned(
                  right: 3,
                  top: 3,
                  child: Semantics(
                    button: true,
                    label: context.t(favorite ? 'park.removeFavorite' : 'park.addFavorite'),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => context.read<AppState>().toggleFavorite(park.id),
                      child: SizedBox.square(
                        dimension: 48,
                        child: Center(
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(color: c.surface, shape: BoxShape.circle),
                            alignment: Alignment.center,
                            child: KappIcon(
                              favorite ? KappIcons.heartFilled : KappIcons.heart,
                              size: 18,
                              color: c.accent,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(park.name, style: KappText.heading.copyWith(color: c.text)),
              ),
              KappIcon(KappIcons.star, size: 14, color: c.text),
              const SizedBox(width: 4),
              Text(context.format.rating(park.rating), style: KappText.caption.copyWith(color: c.text)),
            ],
          ),
          const SizedBox(height: 6),
          Text(caption ?? parkDistanceAndDogs(context, park), style: KappText.caption.copyWith(color: c.muted)),
          if (park.friendsHere > 0) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                FaceStack(photos: visitors.map((d) => d.photo).take(3).toList()),
                const SizedBox(width: 8),
                Text(
                  context.plural('park.friendsHere', park.friendsHere),
                  style: KappText.caption.copyWith(color: c.accent),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// "1,2 km · 6 koera praegu" or "8,2 km · praegu vaikne".
String parkDistanceAndDogs(BuildContext context, Park park) {
  final dogs = context.watch<AppState>().visitorsOf(park.id).length;
  final activity = dogs == 0 ? context.t('park.quietNow') : context.plural('park.dogsNow', dogs);
  return '${context.format.km(park.distanceKm)} · $activity';
}

/// The coloured tag on a park photo, e.g. "Aiaga · vesi" or "Mere ääres · vesi".
class ParkTag extends StatelessWidget {
  const ParkTag({super.key, required this.park});

  final Park park;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final parts = [
      if (park.fenced) context.t('park.tagFenced'),
      if (park.seaside) context.t('park.tagSeaside'),
      if (park.water) context.t('park.tagWater'),
    ];
    if (parts.isEmpty) return const SizedBox();
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 5, 10, 5),
      decoration: BoxDecoration(color: c.mapPark, borderRadius: KappRadius.round),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          KappIcon(park.seaside ? KappIcons.waves : KappIcons.trees, size: 14, color: c.mapPinInk),
          const SizedBox(width: 6),
          Text(parts.join(' · '), style: KappText.caption.copyWith(color: c.mapPinInk)),
        ],
      ),
    );
  }
}

/// Small overlapping dog photos (the "Faces" in Figma).
class FaceStack extends StatelessWidget {
  const FaceStack({super.key, required this.photos, this.size = 26});

  final List<String> photos;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    const overlap = 8.0;
    return SizedBox(
      width: photos.isEmpty ? 0 : size + (photos.length - 1) * (size - overlap),
      height: size,
      child: Stack(
        children: [
          for (var i = 0; i < photos.length; i++)
            Positioned(
              left: i * (size - overlap),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(size * 0.3),
                  border: Border.all(color: c.surface, width: 2),
                ),
                child: Photo(photos[i], size: size - 4, radius: size * 0.3 - 2),
              ),
            ),
        ],
      ),
    );
  }
}

/// Figma "Card / Nearest Park": photo, name, "Lähim park · 1,2 km · 6 koera" and the
/// "Oleme siin" button that opens the check-in.
class NearestParkCard extends StatelessWidget {
  const NearestParkCard({super.key, required this.park, required this.onOpen, required this.onCheckIn});

  final Park park;
  final VoidCallback onOpen;
  final VoidCallback onCheckIn;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dogs = context.watch<AppState>().visitorsOf(park.id).length;
    return KappCard(
      onTap: onOpen,
      shadow: true,
      radius: KappRadius.large,
      padding: const EdgeInsets.fromLTRB(10, 12, 12, 12),
      child: Row(
        children: [
          Photo(park.photo, size: 52, radius: 12),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(park.name, style: KappText.label.copyWith(color: c.text)),
                const SizedBox(height: 2),
                Text(
                  '${context.t('park.nearest')} · ${context.format.km(park.distanceKm)} · ${context.plural('common.dogs', dogs)}',
                  style: KappText.caption.copyWith(color: c.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          KappButton(label: context.t('park.weAreHere'), onPressed: onCheckIn, expand: false, small: true),
        ],
      ),
    );
  }
}
