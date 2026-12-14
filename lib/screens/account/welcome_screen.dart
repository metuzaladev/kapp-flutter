import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/demo_data.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/text_styles.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/park_card.dart';

/// Figma "Welcome": Freddy's photo, a live note from the nearest park and the first actions.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final photoHeight = MediaQuery.sizeOf(context).height * 0.62;
    return Scaffold(
      backgroundColor: c.background,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: photoHeight,
            // Freddy's head is on the left side of the photo, so the crop keeps the left part.
            child: Image.asset(Photos.freddy, fit: BoxFit.cover, alignment: const Alignment(-0.7, -1)),
          ),
          // The photo fades into the background colour.
          Positioned(
            top: photoHeight * 0.45,
            left: 0,
            right: 0,
            height: photoHeight * 0.56,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [c.background.withValues(alpha: 0), c.background],
                ),
              ),
            ),
          ),
          SafeArea(
            // On a tall phone the Spacer pushes the text to the bottom. On a small phone or in
            // landscape there is not enough height, so the content scrolls instead of overflowing:
            // the scroll view is at least as tall as the screen and IntrinsicHeight lets the
            // Spacer work inside it.
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(child: _content(context)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(KappSpace.screen, KappSpace.s8, KappSpace.screen, KappSpace.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _LocationPill(),
          const Spacer(),
          const _LiveParkCard(),
          const SizedBox(height: KappSpace.s24),
          Text(
            context.t('welcome.wordmark'),
            style: KappText.hero.copyWith(color: c.text, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: KappSpace.s8),
          Text(context.t('welcome.title'), style: KappText.hero.copyWith(color: c.text)),
          const SizedBox(height: KappSpace.s12),
          Text(context.t('welcome.body'), style: KappText.body.copyWith(color: c.muted)),
          const SizedBox(height: KappSpace.s24),
          KappButton(
            label: context.t('welcome.start'),
            trailingArrow: true,
            onPressed: () => context.push(Routes.onboardingDiscover),
          ),
          const SizedBox(height: KappSpace.s12),
          KappButton(
            label: context.t('auth.continueWithApple'),
            icon: KappIcons.apple,
            style: ButtonStyleKind.apple,
            // Sign in with Apple needs a paid Apple developer account; disabled until then.
            onPressed: null,
          ),
          KappLink(label: context.t('welcome.haveAccount'), center: true, onPressed: () => context.push(Routes.logIn)),
          // Opens the app with the sample account and the demo tour (for a teacher).
          KappButton(
            label: context.t('welcome.demo'),
            icon: KappIcons.sparkles,
            style: ButtonStyleKind.secondary,
            small: true,
            onPressed: () {
              context.read<AppState>().signIn();
              context.go(Routes.demoGuide);
            },
          ),
        ],
      ),
    );
  }
}

class _LocationPill extends StatelessWidget {
  const _LocationPill();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 6, 12, 6),
      decoration: BoxDecoration(color: c.surface.withValues(alpha: 0.85), borderRadius: KappRadius.round),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          KappIcon(KappIcons.mapPin, size: 14, color: c.text),
          const SizedBox(width: 6),
          Text(context.t('welcome.location'), style: KappText.caption.copyWith(color: c.text)),
        ],
      ),
    );
  }
}

/// "6 koera Politseiaia pargis · Luna, Rex ja Charlie mängivad" with a live dot.
class _LiveParkCard extends StatelessWidget {
  const _LiveParkCard();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = context.watch<AppState>();
    final park = app.nearestPark;
    final dogs = app.visitorsOf(park.id);
    return KappCard(
      shadow: true,
      padding: const EdgeInsets.all(KappSpace.s12),
      child: Row(
        children: [
          FaceStack(photos: dogs.map((d) => d.photo).take(3).toList(), size: 34),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.t('welcome.liveTitle', {
                    'dogs': context.plural('common.dogs', dogs.length),
                    'park': park.shortName,
                  }),
                  style: KappText.label.copyWith(color: c.text),
                ),
                Text(
                  context.t('welcome.livePlaying', {'names': context.listOf(dogs.take(3).map((d) => d.name).toList())}),
                  style: KappText.caption.copyWith(color: c.muted),
                ),
              ],
            ),
          ),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: c.brand, shape: BoxShape.circle),
          ),
        ],
      ),
    );
  }
}
