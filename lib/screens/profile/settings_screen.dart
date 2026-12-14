import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../theme/colors.dart';
import '../../widgets/cards.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Figma "Settings / Overview (uus)": profile and preferences, language, appearance and account.
///
/// The rows "Asukoht", "Abi ja tugi" and "Lisa koertepark" come from the earlier settings
/// design so that every screen stays reachable.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _languages = {'et': 'eesti', 'en': 'English', 'ru': 'русский'};

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = context.watch<AppState>();
    final currentLanguage = _languages[context.languageCode]!;
    return KappScreen(
      title: context.t('settings.title'),
      subtitle: context.t('settings.subtitle'),
      children: [
        ListRow(
          icon: KappIcons.user,
          title: context.t('settings.editProfile'),
          subtitle: context.t('settings.editProfileBody'),
          onTap: () => context.push(Routes.editProfile),
        ),
        ListRow(
          icon: KappIcons.bell,
          title: context.t('settings.notifications'),
          subtitle: context.t('settings.notificationsBody'),
          onTap: () => context.push(Routes.notificationSettings),
        ),
        ListRow(
          icon: KappIcons.lock,
          title: context.t('settings.privacy'),
          subtitle: context.t('settings.privacyBody'),
          onTap: () => context.push(Routes.privacy),
        ),
        ListRow(
          icon: KappIcons.mapPin,
          title: context.t('settings.location'),
          subtitle: context.t('settings.locationBody', {'region': app.preferredRegion, 'km': app.searchRadiusKm}),
          onTap: () => context.push(Routes.locationSettings),
        ),
        ListRow(
          icon: KappIcons.circleHelp,
          title: context.t('settings.help'),
          subtitle: context.t('settings.helpBody'),
          onTap: () => context.push(Routes.help),
        ),
        ListRow(
          icon: KappIcons.plus,
          title: context.t('settings.addPark'),
          subtitle: context.t('settings.addParkBody'),
          onTap: () => context.push(Routes.addPark),
        ),
        SectionHeading(context.t('settings.language')),
        GroupCard(
          children: [
            GroupRow(
              label: context.t('settings.automatic', {'language': currentLanguage}),
              selected: app.locale == null,
              onTap: () => app.setLocale(null),
            ),
            for (final entry in _languages.entries)
              GroupRow(
                label: entry.value,
                selected: app.locale?.languageCode == entry.key,
                onTap: () => app.setLocale(Locale(entry.key)),
              ),
          ],
        ),
        SectionHeading(context.t('settings.appearance')),
        GroupCard(
          children: [
            for (final mode in ThemeMode.values)
              GroupRow(
                label: context.t('settings.theme.${mode.name}'),
                selected: app.themeMode == mode,
                onTap: () => app.setThemeMode(mode),
              ),
          ],
        ),
        SectionHeading(context.t('settings.account')),
        ListRow(
          icon: KappIcons.shield,
          title: context.t('settings.legal'),
          subtitle: context.t('settings.legalBody'),
          onTap: () => context.push(Routes.legal('privacy')),
        ),
        ListRow(
          icon: KappIcons.user,
          title: context.t('settings.logOut'),
          subtitle: context.t('settings.logOutBody'),
          onTap: () => context.read<AppState>().signOut(),
        ),
        ListRow(
          icon: KappIcons.triangleAlert,
          title: context.t('settings.deleteAccount'),
          subtitle: context.t('settings.deleteAccountBody'),
          titleColor: c.danger,
          onTap: () => context.push(Routes.deleteAccount),
        ),
      ],
    );
  }
}
