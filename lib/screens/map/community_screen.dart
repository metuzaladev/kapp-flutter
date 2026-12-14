import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/text_styles.dart';
import '../../widgets/chips.dart';
import '../../widgets/feed_post_card.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Filters of the community feed. `null` means "Lähedal" (everything nearby).
const _feedFilters = <PlaceCategory?>[null, PlaceCategory.cafe, PlaceCategory.park, PlaceCategory.beach];

/// Figma "Explore / Community": dog-friendly places recommended by other owners.
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  PlaceCategory? _filter;

  bool _matches(FeedPost post) {
    if (_filter == null) return true;
    final category = context.watch<AppState>().place(post.placeId).category;
    return category == _filter || (_filter == PlaceCategory.park && category == PlaceCategory.trail);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final posts = app.feed.where(_matches).toList();
    return Stack(
      children: [
        KappScreen(
          showBack: false,
          title: context.t('community.title'),
          subtitle: context.t('community.subtitle'),
          children: [
            SegmentedPills(
              labels: [context.t('community.map'), context.t('community.explore')],
              selected: 1,
              onSelected: (i) => i == 0 ? context.go(Routes.map) : null,
            ),
            ChipRow(
              padding: 0,
              children: [
                for (final filter in _feedFilters)
                  KappChip(
                    label: context.t(filter == null ? 'community.nearby' : 'community.filter.${filter.name}'),
                    icon: switch (filter) {
                      null => KappIcons.navigation,
                      PlaceCategory.cafe => KappIcons.coffee,
                      PlaceCategory.beach => KappIcons.waves,
                      _ => KappIcons.trees,
                    },
                    selected: _filter == filter,
                    onTap: () => setState(() => _filter = filter),
                  ),
              ],
            ),
            if (posts.isEmpty) Text(context.t('community.empty'), style: KappText.body),
            for (final post in posts)
              FeedPostCard(post: post, onShowOnMap: () => context.push(Routes.place(post.placeId))),
            const SizedBox(height: 64),
          ],
        ),
        Positioned(
          right: KappSpace.screen,
          bottom: MediaQuery.paddingOf(context).bottom + KappSpace.s16,
          child: _SuggestButton(onTap: () => context.push(Routes.suggestPlace)),
        ),
      ],
    );
  }
}

class _SuggestButton extends StatelessWidget {
  const _SuggestButton({required this.onTap});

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
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: c.brand,
            borderRadius: KappRadius.round,
            boxShadow: [BoxShadow(color: c.shadow, offset: const Offset(0, 6), blurRadius: 20)],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              KappIcon(KappIcons.plus, size: 20, color: c.onBrand),
              const SizedBox(width: 8),
              Text(context.t('community.suggest'), style: KappText.label.copyWith(color: c.onBrand)),
            ],
          ),
        ),
      ),
    );
  }
}
