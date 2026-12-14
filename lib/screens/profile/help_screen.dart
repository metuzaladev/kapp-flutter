import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/text_styles.dart';
import '../../widgets/badges.dart';
import '../../widgets/cards.dart';
import '../../widgets/inputs.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Figma "Support / Help": common questions and ways to report a problem.
class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  String _query = '';

  /// Opens the answer to a question in a bottom sheet.
  void _showAnswer(String topic) {
    showKappSheet<void>(
      context,
      (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(KappSpace.screen, 10, KappSpace.screen, KappSpace.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: spaced([
              const SheetHandle(),
              Text(context.t('help.$topic.title'), style: KappText.title),
              Text(context.t('help.$topic.answer'), style: KappText.body.copyWith(color: context.colors.muted)),
            ], KappSpace.s16),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final topics = [
      (icon: KappIcons.sparkles, key: 'demo', onTap: () => context.push(Routes.demoGuide)),
      (icon: KappIcons.pawPrint, key: 'paws', onTap: () => context.push(Routes.earn)),
      (icon: KappIcons.circleHelp, key: 'presence', onTap: () => _showAnswer('presence')),
      (icon: KappIcons.users, key: 'friends', onTap: () => _showAnswer('friends')),
      (
        icon: KappIcons.triangleAlert,
        key: 'problem',
        onTap: () => context.push(Routes.reportIssue(app.nearestPark.id)),
      ),
      (icon: KappIcons.flag, key: 'user', onTap: () => context.push(Routes.friends)),
    ];
    final query = _query.toLowerCase();
    return KappScreen(
      title: context.t('help.title'),
      subtitle: context.t('help.subtitle'),
      children: [
        SearchField(
          label: context.t('help.search'),
          hint: context.t('help.searchHint'),
          onChanged: (value) => setState(() => _query = value),
        ),
        for (final topic in topics)
          if (context.t('help.${topic.key}.title').toLowerCase().contains(query))
            ListRow(
              icon: topic.icon,
              title: context.t('help.${topic.key}.title'),
              subtitle: context.t('help.${topic.key}.subtitle'),
              onTap: topic.onTap,
            ),
        InfoCard(title: context.t('help.writeUs'), body: context.t('help.writeUsBody')),
      ],
    );
  }
}
