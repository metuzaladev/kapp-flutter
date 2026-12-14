import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../data/demo_data.dart';
import '../l10n/translations.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/text_styles.dart';
import 'kapp_icon.dart';
import 'map.dart';

/// An icon in a soft square with a bold title and a short explanation
/// (onboarding, location permission and the reset password steps).
class FeatureRow extends StatelessWidget {
  const FeatureRow({super.key, required this.icon, required this.title, required this.body});

  final String icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: c.soft, borderRadius: KappRadius.small),
          alignment: Alignment.center,
          child: KappIcon(icon, size: 20, color: c.accent),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: KappText.label.copyWith(color: c.text)),
              const SizedBox(height: 2),
              Text(body, style: KappText.caption.copyWith(color: c.muted)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Onboarding progress: the current page is a long bar, the others short ones.
class PageDots extends StatelessWidget {
  const PageDots({super.key, required this.index, required this.count});

  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        for (var i = 0; i < count; i++)
          Container(
            margin: const EdgeInsets.only(right: 6),
            width: i == index ? 24 : 8,
            height: 6,
            decoration: BoxDecoration(color: i == index ? c.brand : c.border, borderRadius: KappRadius.round),
          ),
      ],
    );
  }
}

/// A small, still map with dogs in the nearby parks (onboarding and location permission).
class DogMapPreview extends StatelessWidget {
  const DogMapPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final parks = app.parks.where((p) => p.dogsNow > 0).toList();
    return ClipRRect(
      borderRadius: KappRadius.card,
      child: SizedBox(
        height: 230,
        child: KappMap(
          center: userLocation,
          zoom: 12.6,
          interactive: false,
          markers: [
            for (final park in parks)
              Marker(
                point: park.location,
                width: DogPin.width,
                height: DogPin.height,
                child: DogPin(
                  photos: app.visitorsOf(park.id).map((d) => d.photo).toList(),
                  label: context.plural('common.dogs', park.dogsNow),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
