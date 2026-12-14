import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/text_styles.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Figma "Legal / Consent": a new account accepts the terms before using the app.
class ConsentScreen extends StatelessWidget {
  const ConsentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return KappScreen(
      showBack: false,
      title: context.t('legal.consentTitle'),
      children: [
        Text(context.t('legal.consentBody'), style: KappText.body.copyWith(color: c.muted)),
        ListRow(
          icon: KappIcons.info,
          title: context.t('legal.termsTitle'),
          subtitle: context.t('legal.openAndRead'),
          onTap: () => context.push(Routes.legal('terms')),
        ),
        ListRow(
          icon: KappIcons.shield,
          title: context.t('legal.privacyTitle'),
          subtitle: context.t('legal.openAndRead'),
          onTap: () => context.push(Routes.legal('privacy')),
        ),
      ],
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          KappButton(
            label: context.t('legal.agree'),
            onPressed: () {
              context.read<AppState>().acceptTerms();
              context.go(Routes.locationPermission);
            },
          ),
          KappLink(
            label: context.t('settings.logOut'),
            center: true,
            onPressed: () => context.read<AppState>().signOut(),
          ),
        ],
      ),
    );
  }
}

/// Figma "Legal / Privacy": the privacy policy, and the terms of use in the same layout.
class LegalDocumentScreen extends StatelessWidget {
  const LegalDocumentScreen({super.key, required this.document});

  /// "privacy" or "terms".
  final String document;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final key = document == 'terms' ? 'legal.terms' : 'legal.privacy';
    return KappScreen(
      title: context.t('$key.title'),
      subtitle: context.t('legal.version', {'version': '2026-10-05'}),
      children: [
        for (var section = 1; section <= 4; section++)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.t('$key.section${section}Title'), style: KappText.heading.copyWith(color: c.text)),
              const SizedBox(height: KappSpace.s8),
              Text(context.t('$key.section${section}Body'), style: KappText.body.copyWith(color: c.muted)),
            ],
          ),
      ],
    );
  }
}
