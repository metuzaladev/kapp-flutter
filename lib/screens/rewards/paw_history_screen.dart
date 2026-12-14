import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../l10n/translations.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/text_styles.dart';
import '../../widgets/cards.dart';
import '../../widgets/screen.dart';
import 'paw_widgets.dart';

/// "Käppade ajalugu": every paw earned and spent, newest first.
class PawHistoryScreen extends StatelessWidget {
  const PawHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = context.watch<AppState>();
    final history = app.pawHistory;
    final earned = history.where((e) => e.amount > 0).fold(0, (sum, e) => sum + e.amount);
    final spent = history.where((e) => e.amount < 0).fold(0, (sum, e) => sum - e.amount);
    return KappScreen(
      title: context.t('paws.title'),
      subtitle: context.t('paws.subtitle'),
      gap: KappSpace.s12,
      children: [
        Row(
          children: [
            Expanded(
              child: _Total(label: context.t('paws.earned'), value: '+$earned'),
            ),
            const SizedBox(width: KappSpace.s12),
            Expanded(
              child: _Total(label: context.t('paws.spent'), value: '−$spent'),
            ),
            const SizedBox(width: KappSpace.s12),
            Expanded(
              child: _Total(label: context.t('paws.balance'), value: '${app.points}', strong: true),
            ),
          ],
        ),
        const SizedBox(height: KappSpace.s4),
        for (final entry in history) PawHistoryRow(entry: entry),
        Text(context.t('rewards.note'), style: KappText.caption.copyWith(color: c.muted)),
      ],
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.label, required this.value, this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return KappCard(
      color: strong ? c.brand : null,
      padding: const EdgeInsets.symmetric(horizontal: KappSpace.s12, vertical: KappSpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: KappText.caption.copyWith(color: strong ? c.onBrand : c.muted)),
          const SizedBox(height: 4),
          Text(value, style: KappText.title.copyWith(color: strong ? c.onBrand : c.text)),
        ],
      ),
    );
  }
}
