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
import '../../widgets/badges.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';
import 'paw_widgets.dart';
import 'rewards_screen.dart';

/// "Kuidas teenida": every way to earn paws, this week's challenges and the levels.
class EarnScreen extends StatelessWidget {
  const EarnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = context.watch<AppState>();
    final level = currentLevel(app.points);
    return KappScreen(
      title: context.t('earn.title'),
      subtitle: context.t('earn.subtitle'),
      children: [
        const _Steps(),
        SectionHeading(context.t('earn.everyDay')),
        for (final e in pawEarnings.where((e) => e.daily)) _EarnRow(e.key, e.icon, e.points),
        SectionHeading(context.t('earn.community')),
        for (final e in pawEarnings.where((e) => !e.daily)) _EarnRow(e.key, e.icon, e.points),
        SectionHeading(context.t('earn.challenges')),
        Text(context.t('earn.challengesBody'), style: KappText.bodySmall.copyWith(color: c.muted)),
        for (final challenge in app.challenges) _ChallengeCard(challenge: challenge),
        SectionHeading(context.t('earn.levels')),
        for (final l in rewardLevels) _LevelRow(level: l, current: l.number == level.number),
        InfoCard(
          title: context.t('rewards.honestyTitle'),
          body: context.t('rewards.honestyBody'),
          icon: KappIcons.shield,
        ),
        KappButton(label: context.t('earn.toShops'), icon: KappIcons.store, onPressed: () => context.push(Routes.shop)),
        Text(context.t('rewards.note'), style: KappText.caption.copyWith(color: c.muted)),
      ],
    );
  }
}

/// Three steps in a blue card: do → it is confirmed → spend.
class _Steps extends StatelessWidget {
  const _Steps();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    const steps = [
      (key: 'do', icon: KappIcons.footprints),
      (key: 'confirm', icon: KappIcons.circleCheck),
      (key: 'spend', icon: KappIcons.store),
    ];
    return Container(
      padding: const EdgeInsets.all(KappSpace.s20),
      decoration: BoxDecoration(color: c.brand, borderRadius: KappRadius.large),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.t('earn.stepsTitle'), style: KappText.title.copyWith(color: c.onBrand)),
          const SizedBox(height: KappSpace.s16),
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0) const SizedBox(height: KappSpace.s12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(color: c.onBrand.withValues(alpha: 0.18), shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: KappIcon(steps[i].icon, size: 18, color: c.onBrand),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${i + 1}. ${context.t('earn.step.${steps[i].key}.title')}',
                        style: KappText.label.copyWith(color: c.onBrand),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        context.t('earn.step.${steps[i].key}.body'),
                        style: KappText.caption.copyWith(color: c.onBrand.withValues(alpha: 0.85)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _EarnRow extends StatelessWidget {
  const _EarnRow(this.keyName, this.icon, this.points);

  final String keyName;
  final String icon;
  final int points;

  @override
  Widget build(BuildContext context) {
    return ListRow(
      icon: icon,
      title: context.t('rewards.earn.$keyName.title'),
      subtitle: context.t('rewards.earn.$keyName.how'),
      trailing: KappTag(label: '+$points', icon: KappIcons.pawPrint),
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({required this.challenge});

  final PawChallenge challenge;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return KappCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(
                challenge.isComplete ? KappIcons.check : challenge.icon,
                color: challenge.isComplete ? c.brand : c.soft,
                iconColor: challenge.isComplete ? c.onBrand : c.accent,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.t('earn.challenge.${challenge.key}'), style: KappText.label),
                    const SizedBox(height: 2),
                    Text(
                      challenge.isComplete
                          ? context.t('earn.challengeDone')
                          : context.t('earn.progress', {'done': challenge.done, 'goal': challenge.goal}),
                      style: KappText.caption.copyWith(color: c.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              KappTag(
                label: '+${challenge.reward}',
                icon: KappIcons.pawPrint,
                color: challenge.isComplete ? c.brand : null,
                textColor: challenge.isComplete ? c.onBrand : null,
              ),
            ],
          ),
          const SizedBox(height: KappSpace.s12),
          PawProgress(value: challenge.done / challenge.goal),
        ],
      ),
    );
  }
}

class _LevelRow extends StatelessWidget {
  const _LevelRow({required this.level, required this.current});

  final RewardLevel level;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return KappCard(
      color: current ? c.soft : null,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: KappColors.rewardLevels[level.number - 1], shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text('${level.number}', style: KappText.heading.copyWith(color: KappColors.onReward)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.t(level.nameKey), style: KappText.label),
                const SizedBox(height: 2),
                Text(
                  context.t('earn.perk.${level.nameKey.split('.').last}'),
                  style: KappText.caption.copyWith(color: c.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          current
              ? KappTag(label: context.t('earn.youAreHere'), color: c.brand, textColor: c.onBrand)
              : Text(context.t('earn.from', {'points': level.from}), style: KappText.caption.copyWith(color: c.muted)),
        ],
      ),
    );
  }
}
