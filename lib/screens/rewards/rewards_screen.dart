import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../l10n/format.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/text_styles.dart';
import '../../widgets/badges.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';
import 'paw_widgets.dart';

/// A Käpad level and how many paws it needs.
class RewardLevel {
  const RewardLevel(this.number, this.nameKey, this.from);

  final int number;
  final String nameKey;
  final int from;
}

const rewardLevels = [
  RewardLevel(1, 'rewards.level.puppy', 0),
  RewardLevel(2, 'rewards.level.walker', 150),
  RewardLevel(3, 'rewards.level.parkFriend', 300),
  RewardLevel(4, 'rewards.level.parkLegend', 500),
  RewardLevel(5, 'rewards.level.packLeader', 800),
];

RewardLevel currentLevel(int points) => rewardLevels.lastWhere((l) => points >= l.from);

RewardLevel? nextLevel(int points) => rewardLevels.where((l) => l.from > points).firstOrNull;

/// Figma "Rewards / Käpad": balance, level, streak and ways to earn.
class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = context.watch<AppState>();
    return KappScreen(
      title: context.t('rewards.title'),
      subtitle: context.t('rewards.subtitle'),
      children: [
        _BalanceCard(points: app.points),
        KappButton(
          label: context.t('rewards.useInShop'),
          style: ButtonStyleKind.secondary,
          trailingArrow: true,
          onPressed: () => context.push(Routes.shop),
        ),
        _StreakCard(days: app.streakDays),
        SectionHeading(
          context.t('rewards.howToEarn'),
          action: KappLink(label: context.t('rewards.seeAll'), onPressed: () => context.push(Routes.earn)),
        ),
        for (final e in pawEarnings.take(4))
          ListRow(
            icon: e.icon,
            title: context.t('rewards.earn.${e.key}.title'),
            subtitle: context.t('rewards.earn.${e.key}.body'),
            trailing: KappTag(label: '+${e.points}', icon: KappIcons.pawPrint),
          ),
        KappButton(
          label: context.t('rewards.allWays'),
          style: ButtonStyleKind.secondary,
          trailingArrow: true,
          onPressed: () => context.push(Routes.earn),
        ),
        SectionHeading(
          context.t('rewards.recent'),
          action: KappLink(label: context.t('rewards.history'), onPressed: () => context.push(Routes.pawHistory)),
        ),
        for (final entry in app.pawHistory.take(4)) PawHistoryRow(entry: entry),
        InfoCard(
          title: context.t('rewards.honestyTitle'),
          body: context.t('rewards.honestyBody'),
          icon: KappIcons.shield,
        ),
        Text(context.t('rewards.note'), style: KappText.caption.copyWith(color: c.muted)),
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.points});

  final int points;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final level = currentLevel(points);
    final next = nextLevel(points);
    final progress = next == null ? 1.0 : (points - level.from) / (next.from - level.from);
    return Container(
      padding: const EdgeInsets.all(KappSpace.s20),
      decoration: BoxDecoration(color: c.brand, borderRadius: KappRadius.large),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(context.t('rewards.balance'), style: KappText.label.copyWith(color: c.onBrand)),
              ),
              // Flexible + ellipsis: a long level name is shortened on a narrow phone.
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: c.onBrand.withValues(alpha: 0.18), borderRadius: KappRadius.round),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      KappIcon(KappIcons.trophy, size: 14, color: c.onBrand),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          context.t('rewards.levelBadge', {'name': context.t(level.nameKey), 'number': level.number}),
                          style: KappText.caption.copyWith(color: c.onBrand),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: KappSpace.s12),
          // The big number shrinks a little on a narrow phone instead of overflowing.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(context.format.number(points), style: KappText.display.copyWith(color: c.onBrand)),
                const SizedBox(width: 8),
                Text(context.t('rewards.unit'), style: KappText.title.copyWith(color: c.onBrand)),
              ],
            ),
          ),
          const SizedBox(height: KappSpace.s12),
          ClipRRect(
            borderRadius: KappRadius.round,
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 12,
              color: c.onBrand,
              backgroundColor: c.onBrand.withValues(alpha: 0.25),
            ),
          ),
          const SizedBox(height: KappSpace.s8),
          Text(
            next == null
                ? context.t('rewards.topLevel')
                : context.t('rewards.toNextLevel', {
                    'paws': context.plural('rewards.balanceLabel', next.from - points),
                    'level': context.t(next.nameKey),
                  }),
            style: KappText.caption.copyWith(color: c.onBrand),
          ),
        ],
      ),
    );
  }
}

/// "5 päeva järjest õues" with one tile per weekday (Figma "Streak Tile").
class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final now = DateTime.now();
    final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
    return KappCard(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text(context.plural('rewards.streak', days), style: KappText.heading)),
              Text(context.t('rewards.perDay'), style: KappText.caption.copyWith(color: c.muted)),
            ],
          ),
          const SizedBox(height: KappSpace.s12),
          // Seven equal columns; a tile is 36 px wide, or narrower on a small phone.
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        constraints: const BoxConstraints(maxWidth: 36),
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        height: 36,
                        decoration: BoxDecoration(color: i < days ? c.brand : c.soft, borderRadius: KappRadius.small),
                        alignment: Alignment.center,
                        child: KappIcon(KappIcons.pawPrint, size: 18, color: i < days ? c.onBrand : c.accent),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.format.weekdayLetter(monday.add(Duration(days: i))),
                        style: KappText.micro.copyWith(color: c.muted),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
