import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/connection.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../theme/colors.dart';
import '../../theme/text_styles.dart';
import '../../widgets/buttons.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Figma "Offline State": shown from the map when there is no internet connection.
class OfflineScreen extends StatelessWidget {
  const OfflineScreen({super.key});

  Future<void> _retry(BuildContext context) async {
    final online = await hasInternet();
    if (!context.mounted) return;
    if (online) {
      showDone(context, 'offline.back');
      context.go(Routes.map);
    } else {
      showDone(context, 'offline.still');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return KappScreen(
      title: context.t('offline.title'),
      subtitle: context.t('offline.subtitle'),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: KappIcon(KappIcons.trees, size: 56, color: c.accent),
        ),
        Text(context.t('offline.body'), style: KappText.body.copyWith(color: c.muted)),
        KappButton(label: context.t('offline.retry'), onPressed: () => _retry(context)),
        KappButton(
          label: context.t('offline.favorites'),
          style: ButtonStyleKind.secondary,
          onPressed: () => context.push(Routes.favorites),
        ),
      ],
    );
  }
}
