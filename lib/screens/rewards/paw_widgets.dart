import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../l10n/format.dart';
import '../../l10n/translations.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/text_styles.dart';
import '../../widgets/cards.dart';
import '../../widgets/kapp_icon.dart';

/// Ways to earn paws. Shown in short on the Käpad screen and in full on "Kuidas teenida".
/// `daily` ones can be done every day, the others come from the community.
const pawEarnings = [
  (key: 'walk', icon: KappIcons.footprints, points: 10, daily: true),
  (key: 'checkIn', icon: KappIcons.mapPin, points: 5, daily: true),
  (key: 'streak', icon: KappIcons.flame, points: 5, daily: true),
  (key: 'review', icon: KappIcons.star, points: 5, daily: false),
  (key: 'newPlace', icon: KappIcons.sparkles, points: 15, daily: false),
  (key: 'booking', icon: KappIcons.scissors, points: 20, daily: false),
  (key: 'friendJoins', icon: KappIcons.users, points: 25, daily: false),
];

String pawReasonIcon(PawReason reason) => switch (reason) {
  PawReason.walk => KappIcons.footprints,
  PawReason.checkIn => KappIcons.mapPin,
  PawReason.review => KappIcons.star,
  PawReason.newPlace => KappIcons.sparkles,
  PawReason.friendJoins => KappIcons.users,
  PawReason.booking => KappIcons.scissors,
  PawReason.streak => KappIcons.flame,
  PawReason.challenge => KappIcons.trophy,
  PawReason.redeem => KappIcons.shoppingBag,
};

/// "+10 käppa" style amount, in the accent colour when earned and muted when spent.
class PawAmount extends StatelessWidget {
  const PawAmount(this.amount, {super.key});

  final int amount;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = amount >= 0 ? c.accent : c.muted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(amount >= 0 ? '+$amount' : '−${-amount}', style: KappText.label.copyWith(color: color)),
        const SizedBox(width: 4),
        KappIcon(KappIcons.pawPrint, size: 14, color: color),
      ],
    );
  }
}

/// One line of the Käpad history: what happened, where and when, and how many paws.
class PawHistoryRow extends StatelessWidget {
  const PawHistoryRow({super.key, required this.entry});

  final PawEntry entry;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final spent = entry.amount < 0;
    final detail = entry.reason == PawReason.streak
        ? context.plural('paws.streakDays', int.tryParse(entry.detail) ?? 1)
        : entry.detail;
    return KappCard(
      padding: const EdgeInsets.symmetric(horizontal: KappSpace.s16, vertical: KappSpace.s12),
      child: Row(
        children: [
          IconBadge(
            pawReasonIcon(entry.reason),
            size: 40,
            color: spent ? c.background : c.soft,
            iconColor: spent ? c.muted : c.accent,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.t('paws.reason.${entry.reason.name}'), style: KappText.label),
                const SizedBox(height: 2),
                Text(
                  [if (detail.isNotEmpty) detail, _when(context, entry.time)].join(' · '),
                  style: KappText.caption.copyWith(color: c.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          PawAmount(entry.amount),
        ],
      ),
    );
  }

  static String _when(BuildContext context, DateTime time) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(time.year, time.month, time.day);
    final days = today.difference(day).inDays;
    if (days == 0) return context.t('common.todayAt', {'time': context.format.time(time)});
    if (days == 1) return context.t('paws.yesterday');
    return context.format.shortDate(time);
  }
}

/// A rounded tile in one of the reward colours with an icon — the "logo" of a partner shop
/// and the picture of a shop item.
class PawTile extends StatelessWidget {
  const PawTile({super.key, required this.icon, required this.colorIndex, this.size = 56, this.radius = 16});

  final String icon;
  final int colorIndex;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final color = KappColors.rewardLevels[colorIndex % KappColors.rewardLevels.length];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius)),
      alignment: Alignment.center,
      child: KappIcon(icon, size: size * 0.46, color: const Color(0xFF111A33)),
    );
  }
}

/// A thin progress bar in the brand colour (weekly challenges).
class PawProgress extends StatelessWidget {
  const PawProgress({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ClipRRect(
      borderRadius: KappRadius.round,
      child: LinearProgressIndicator(value: value.clamp(0, 1), minHeight: 8, color: c.brand, backgroundColor: c.soft),
    );
  }
}
