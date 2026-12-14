import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../l10n/translations.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/screen.dart';

/// Figma "Settings / Notifications": which notifications the user wants.
class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return KappScreen(
      title: context.t('notificationSettings.title'),
      subtitle: context.t('notificationSettings.subtitle'),
      children: [
        for (final entry in app.notificationPrefs.entries)
          ToggleRow(
            label: context.t('notificationSettings.${entry.key}'),
            value: entry.value,
            onChanged: (v) => app.setNotificationPref(entry.key, v),
          ),
        KappButton(
          label: context.t('notificationSettings.save'),
          onPressed: () {
            showDone(context, 'common.saved');
            context.pop();
          },
        ),
      ],
    );
  }
}
