import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../data/models.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/text_styles.dart';
import 'cards.dart';
import 'kapp_icon.dart';

/// A map of Tallinn with markers, made with flutter_map (the Flutter version of Leaflet).
///
/// The background map is the free OpenStreetMap map. It needs no account or API key, only
/// the credits in the corner. Its colours are changed to the app's palette, see
/// [appColoredMap]. Markers are ordinary widgets, see [PlacePin], [DogPin], [ClusterPin]
/// and [UserDot].
class KappMap extends StatelessWidget {
  const KappMap({
    super.key,
    required this.center,
    this.zoom = 14,
    this.fit,
    this.markers = const [],
    this.interactive = true,
    this.controller,
    this.showCredits = true,
  });

  final LatLng center;
  final double zoom;

  /// Optional start view that shows several points at once (replaces [center] and [zoom]).
  final CameraFit? fit;
  final List<Marker> markers;
  final bool interactive;
  final MapController? controller;

  /// The map screen shows [MapCredits] itself, above its buttons.
  final bool showCredits;

  /// Widget tests turn this off, because they have no network for the map tiles.
  static bool loadTiles = true;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: center,
        initialZoom: zoom,
        initialCameraFit: fit,
        maxZoom: 19,
        backgroundColor: c.mapPaper,
        interactionOptions: InteractionOptions(
          flags: interactive ? InteractiveFlag.all & ~InteractiveFlag.rotate : InteractiveFlag.none,
        ),
      ),
      children: [
        if (loadTiles)
          ColorFiltered(
            colorFilter: appColoredMap(c),
            child: TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              // OpenStreetMap asks every app to name itself.
              userAgentPackageName: 'ee.icd0018.kapp',
              maxZoom: 19,
            ),
          ),
        MarkerLayer(markers: markers),
        if (showCredits) const Align(alignment: Alignment.bottomRight, child: MapCredits()),
      ],
    );
  }
}

/// Recolours the OpenStreetMap tiles with the app's colours.
///
/// Every pixel gets a brightness between 0 (black) and 1 (white). Black becomes
/// [KappColors.mapInk], white becomes [KappColors.mapPaper] and the rest is mixed in
/// between, so the streets, labels and buildings stay readable but the map matches the
/// app — light blue-grey in the light theme and dark blue in the dark theme.
/// [KappColors.mapOriginalColors] keeps a little of the original colours, so that parks
/// are still greenish and water bluish.
///
/// A colour matrix calculates `new = matrix × [red, green, blue, alpha, 1]` for every
/// pixel; each row below makes one colour channel.
ColorFilter appColoredMap(KappColors c) {
  // How much red, green and blue add to the brightness a human eye sees.
  const red = 0.2126, green = 0.7152, blue = 0.0722;
  final keep = c.mapOriginalColors;

  // One row of the matrix: `ink + (paper − ink) × brightness`, mixed with the original
  // value of this [channel] (0 = red, 1 = green, 2 = blue).
  List<double> row(int channel, double ink, double paper) {
    final change = (paper - ink) * (1 - keep);
    return [
      red * change + (channel == 0 ? keep : 0),
      green * change + (channel == 1 ? keep : 0),
      blue * change + (channel == 2 ? keep : 0),
      0,
      ink * (1 - keep) * 255, // the last column is in 0…255
    ];
  }

  return ColorFilter.matrix([
    ...row(0, c.mapInk.r, c.mapPaper.r),
    ...row(1, c.mapInk.g, c.mapPaper.g),
    ...row(2, c.mapInk.b, c.mapPaper.b),
    0, 0, 0, 1, 0, // alpha stays the same
  ]);
}

/// Pin colour of a place category.
Color categoryColor(KappColors c, PlaceCategory category) => switch (category) {
  PlaceCategory.park || PlaceCategory.trail => c.mapPark,
  PlaceCategory.cafe => c.mapCafe,
  PlaceCategory.beach => c.mapBeach,
  PlaceCategory.service => c.mapService,
  PlaceCategory.vet => c.mapVet,
};

/// Pin icon of a place category.
String categoryIcon(PlaceCategory category) => switch (category) {
  PlaceCategory.park => KappIcons.trees,
  PlaceCategory.trail => KappIcons.footprints,
  PlaceCategory.cafe => KappIcons.coffee,
  PlaceCategory.beach => KappIcons.waves,
  PlaceCategory.service => KappIcons.scissors,
  PlaceCategory.vet => KappIcons.stethoscope,
};

/// A map marker for a [PlacePin] (and an optional [PinLabel] on its right side).
///
/// The marker is placed so that the tip of the pin's tail is exactly on [point]. With a
/// label the marker is wider; the label takes only the room its text needs and the empty
/// rest lets taps through to the map.
Marker placeMarker({required LatLng point, required Widget pin, Widget? label}) {
  final width = label == null ? PlacePin.width : 240.0;
  return Marker(
    point: point,
    width: width,
    height: PlacePin.height,
    alignment: Marker.computePixelAlignment(
      width: width,
      height: PlacePin.height,
      left: PlacePin.width / 2, // middle of the pin …
      top: PlacePin.height, // … at the bottom of its tail
    ),
    child: Row(
      children: [
        pin,
        if (label != null) ...[const SizedBox(width: 4), Flexible(child: label)],
      ],
    ),
  );
}

/// Figma "Map Pin / Place": a coloured bubble with an icon and a small tail.
class PlacePin extends StatelessWidget {
  const PlacePin({super.key, required this.category, this.onTap});

  final PlaceCategory category;
  final VoidCallback? onTap;

  // The bubble is 40 px, the tap area 48 × 48 (Android's minimum tap target).
  static const width = 48.0;
  static const height = 48.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = categoryColor(c, category);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: width,
        height: height,
        child: Column(
          // The tip of the tail is at the bottom edge, exactly on the map point.
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: c.background, width: 2),
              ),
              alignment: Alignment.center,
              child: KappIcon(categoryIcon(category), size: 20, color: c.mapPinInk),
            ),
            _Tail(color: color, width: 12, height: 6),
          ],
        ),
      ),
    );
  }
}

/// Figma "Map Pin / Dog": dog photos in a park, with "6 koera" under a group.
class DogPin extends StatelessWidget {
  const DogPin({super.key, required this.photos, required this.label, this.onTap});

  final List<String> photos;

  /// "6 koera" — shown when there is more than one dog.
  final String label;
  final VoidCallback? onTap;

  static const width = 124.0;
  static const height = 80.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final single = photos.length == 1;
    final avatarSize = single ? 56.0 : 48.0;
    final shown = photos.take(3).toList();
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: avatarSize + (shown.length - 1) * (avatarSize - 14),
            height: avatarSize,
            child: Stack(
              children: [
                for (var i = 0; i < shown.length; i++)
                  Positioned(
                    left: i * (avatarSize - 14),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(avatarSize * 0.32),
                        border: Border.all(color: c.brand, width: 2.5),
                      ),
                      child: Photo(shown[i], size: avatarSize - 5, radius: avatarSize * 0.32 - 2),
                    ),
                  ),
              ],
            ),
          ),
          if (single)
            _Tail(color: c.brand, width: 14, height: 8)
          else
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: c.brand, borderRadius: KappRadius.round),
              child: Text(label, style: KappText.caption.copyWith(color: c.onBrand)),
            ),
        ],
      ),
    );
  }
}

/// Figma "Map Pin / Cluster": several parks close together, with a count.
class ClusterPin extends StatelessWidget {
  const ClusterPin({super.key, required this.count, this.onTap});

  final int count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: c.brand,
          borderRadius: KappRadius.round,
          border: Border.all(color: c.surface, width: 3),
          boxShadow: [BoxShadow(color: c.shadow, offset: const Offset(0, 4), blurRadius: 12)],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            KappIcon(KappIcons.pawPrint, size: 16, color: c.onBrand),
            const SizedBox(width: 4),
            Text('$count', style: KappText.label.copyWith(color: c.onBrand)),
          ],
        ),
      ),
    );
  }
}

/// The user's own position: a dot with a soft halo.
class UserDot extends StatelessWidget {
  const UserDot({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(color: c.brand.withValues(alpha: 0.18), shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: c.brand,
          shape: BoxShape.circle,
          border: Border.all(color: c.surface, width: 3),
        ),
      ),
    );
  }
}

/// A small white label next to a pin, e.g. "Käpakoda ★ 4,9".
class PinLabel extends StatelessWidget {
  const PinLabel({super.key, required this.text, this.rating, this.onTap});

  final String text;
  final String? rating;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: KappRadius.round,
          boxShadow: [BoxShadow(color: c.shadow, offset: const Offset(0, 4), blurRadius: 12)],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: KappText.caption.copyWith(color: c.text),
              ),
            ),
            if (rating != null) ...[
              const SizedBox(width: 6),
              KappIcon(KappIcons.star, size: 12, color: c.accent),
              const SizedBox(width: 2),
              Text(rating!, style: KappText.caption.copyWith(color: c.accent)),
            ],
          ],
        ),
      ),
    );
  }
}

/// The credits OpenStreetMap requires on every map that uses its data.
class MapCredits extends StatelessWidget {
  const MapCredits({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      margin: const EdgeInsets.all(6),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: c.surface.withValues(alpha: 0.8), borderRadius: KappRadius.round),
      child: Text('© OpenStreetMap contributors', style: KappText.micro.copyWith(color: c.muted)),
    );
  }
}

/// The little triangle under a pin.
class _Tail extends StatelessWidget {
  const _Tail({required this.color, required this.width, required this.height});

  final Color color;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(width, height), painter: _TailPainter(color));
}

class _TailPainter extends CustomPainter {
  _TailPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TailPainter old) => old.color != color;
}
