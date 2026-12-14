import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../l10n/describe.dart';
import '../l10n/format.dart';
import '../l10n/translations.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/text_styles.dart';
import 'badges.dart';
import 'cards.dart';
import 'kapp_icon.dart';
import 'map.dart';

/// Icon of an amenity chip.
String amenityIcon(Amenity amenity) => switch (amenity) {
  Amenity.dogsInside => KappIcons.dog,
  Amenity.waterBowl => KappIcons.droplet,
  Amenity.dogTreat => KappIcons.bone,
  Amenity.terrace => KappIcons.coffee,
  Amenity.fenced => KappIcons.fence,
  Amenity.offLeash => KappIcons.footprints,
  Amenity.stream => KappIcons.waves,
  Amenity.shade => KappIcons.trees,
};

/// Figma "Feed / Place Post": a recommendation in the community feed.
class FeedPostCard extends StatefulWidget {
  const FeedPostCard({super.key, required this.post, required this.onShowOnMap});

  final FeedPost post;
  final VoidCallback onShowOnMap;

  @override
  State<FeedPostCard> createState() => _FeedPostCardState();
}

class _FeedPostCardState extends State<FeedPostCard> {
  bool _liked = false;
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = context.watch<AppState>();
    final post = widget.post;
    final author = app.person(post.personId);
    final place = app.place(post.placeId);
    final when = post.hoursAgo < 24 ? context.plural('feed.hoursAgo', post.hoursAgo) : context.t('feed.yesterday');
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.all(KappRadius.r28),
        border: Border.all(color: c.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              children: [
                Photo(author.avatar, size: 36, circle: true),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(personAndDog(context, author), style: KappText.label),
                      Text(
                        '${context.t('feed.action.${post.action.name}')} · $when',
                        style: KappText.caption.copyWith(color: c.muted),
                      ),
                    ],
                  ),
                ),
                KappTag(label: '+${post.points}', icon: KappIcons.pawPrint),
              ],
            ),
          ),
          // Photo with the category
          SizedBox(
            height: 230,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(place.photo, fit: BoxFit.cover),
                Positioned(
                  left: 12,
                  top: 12,
                  child: KappTag(
                    label: context.t('categories.${place.category.name}'),
                    icon: categoryIcon(place.category),
                    color: categoryColor(c, place.category),
                    textColor: c.mapPinInk,
                  ),
                ),
              ],
            ),
          ),
          // Place, amenities and the author's words
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(place.name, style: KappText.title),
                const SizedBox(height: 4),
                Text(
                  [
                    place.district,
                    context.format.km(place.distanceKm),
                    if (post.detail.isNotEmpty) post.detail,
                  ].join(' · '),
                  style: KappText.caption.copyWith(color: c.muted),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final amenity in post.amenities)
                      KappTag(
                        label: context.t('amenities.${amenity.name}'),
                        icon: amenityIcon(amenity),
                        outlined: true,
                        textColor: c.text,
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(post.text, style: KappText.body),
              ],
            ),
          ),
          // Actions
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
            child: Row(
              children: [
                _Action(
                  icon: _liked ? KappIcons.heartFilled : KappIcons.heart,
                  count: post.likes + (_liked ? 1 : 0),
                  label: context.t('feed.like'),
                  onTap: () => setState(() => _liked = !_liked),
                ),
                const SizedBox(width: 8),
                _Action(icon: KappIcons.messageCircle, count: post.comments, label: context.t('feed.comments')),
                const SizedBox(width: 8),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _saved = !_saved),
                  child: Semantics(
                    button: true,
                    label: context.t('feed.save'),
                    child: _TapArea(
                      child: KappIcon(_saved ? KappIcons.bookmarkFilled : KappIcons.bookmark, size: 22, color: c.text),
                    ),
                  ),
                ),
                const Spacer(),
                // Flexible: on a narrow phone the label is shortened with "…".
                Flexible(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.onShowOnMap,
                    child: _TapArea(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          KappIcon(KappIcons.mapPin, size: 18, color: c.accent),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              context.t('feed.onMap'),
                              style: KappText.label.copyWith(color: c.accent),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.count, required this.label, this.onTap});

  final String icon;
  final int count;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: '$label $count',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: _TapArea(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              KappIcon(icon, size: 22, color: context.colors.text),
              const SizedBox(width: 6),
              Text('$count', style: KappText.label),
            ],
          ),
        ),
      ),
    );
  }
}

/// Makes a small icon or label at least 48 × 48 px to tap (Android's minimum), without
/// changing how it looks.
class _TapArea extends StatelessWidget {
  const _TapArea({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      child: Center(widthFactor: 1, heightFactor: 1, child: child),
    );
  }
}
