import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../widgets/cards.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Figma "Settings / Privacy": what the user shares with others.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return KappScreen(
      title: context.t('privacy.title'),
      subtitle: context.t('privacy.subtitle'),
      children: [
        InfoCard(title: context.t('privacy.healthTitle'), body: context.t('privacy.healthBody')),
        ToggleRow(
          label: context.t('privacy.profileVisible'),
          value: app.profileVisibleToFriends,
          onChanged: (v) => app.setPrivacy(profileVisible: v),
        ),
        ToggleRow(
          label: context.t('privacy.friendRequests'),
          value: app.allowFriendRequests,
          onChanged: (v) => app.setPrivacy(friendRequests: v),
        ),
        ListRow(
          icon: KappIcons.mapPin,
          title: context.t('privacy.presence'),
          subtitle: context.t('privacy.presenceBody'),
          onTap: () => context.push(Routes.help),
        ),
        ListRow(
          icon: KappIcons.flag,
          title: context.t('privacy.blocked'),
          subtitle: app.blockedIds.isEmpty
              ? context.t('privacy.blockedBody')
              : context.plural('privacy.blockedCount', app.blockedIds.length),
          onTap: () => context.push(Routes.friends),
        ),
        ListRow(
          icon: KappIcons.shield,
          title: context.t('privacy.safety'),
          subtitle: context.t('privacy.safetyBody'),
          onTap: () => context.push(Routes.help),
        ),
      ],
    );
  }
}
