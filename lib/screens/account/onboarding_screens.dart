import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/demo_data.dart';
import '../../l10n/format.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/text_styles.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/onboarding.dart';
import '../../widgets/screen.dart';

/// Figma "Onboarding / Discover" (page 1 of 2): where the dogs are right now.
class OnboardingDiscoverScreen extends StatelessWidget {
  const OnboardingDiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return KappScreen(
      title: context.t('onboarding.discoverTitle'),
      subtitle: context.t('onboarding.discoverSubtitle'),
      children: [
        const DogMapPreview(),
        const PageDots(index: 0, count: 2),
        FeatureRow(
          icon: KappIcons.mapPin,
          title: context.t('onboarding.seeWhoTitle'),
          body: context.t('onboarding.seeWhoBody'),
        ),
        FeatureRow(
          icon: KappIcons.users,
          title: context.t('onboarding.findCompanyTitle'),
          body: context.t('onboarding.findCompanyBody'),
        ),
      ],
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          KappButton(
            label: context.t('common.next'),
            trailingArrow: true,
            onPressed: () => context.push(Routes.onboardingConnect),
          ),
          KappLink(label: context.t('common.skip'), center: true, onPressed: () => context.push(Routes.signUp)),
        ],
      ),
    );
  }
}

/// Figma "Onboarding / Connect" (page 2 of 2): plans with friends and earning Käpad.
class OnboardingConnectScreen extends StatelessWidget {
  const OnboardingConnectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return KappScreen(
      title: context.t('onboarding.connectTitle'),
      subtitle: context.t('onboarding.connectSubtitle'),
      children: [
        const _PhotoCollage(),
        const PageDots(index: 1, count: 2),
        FeatureRow(
          icon: KappIcons.calendar,
          title: context.t('onboarding.planTitle'),
          body: context.t('onboarding.planBody'),
        ),
        FeatureRow(
          icon: KappIcons.pawPrint,
          title: context.t('onboarding.earnTitle'),
          body: context.t('onboarding.earnBody'),
        ),
      ],
      bottom: KappButton(
        label: context.t('auth.createAccount'),
        trailingArrow: true,
        onPressed: () => context.push(Routes.signUp),
      ),
    );
  }
}

/// Three tilted dog photos and Mari's invitation on top of them.
class _PhotoCollage extends StatelessWidget {
  const _PhotoCollage();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = context.watch<AppState>();
    final mari = app.person('mari');
    final park = app.nearestPark;
    final today = DateTime.now();
    Widget tilted(String photo, double size, double degrees) => Transform.rotate(
      angle: degrees * math.pi / 180,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: KappRadius.large,
          border: Border.all(color: c.surface, width: 4),
          boxShadow: [BoxShadow(color: c.shadow, blurRadius: 16, offset: const Offset(0, 6))],
        ),
        child: Photo(photo, size: size, radius: 20),
      ),
    );
    return SizedBox(
      height: 250,
      child: Stack(
        children: [
          Positioned(left: 8, top: 10, child: tilted(Photos.luna, 130, -6)),
          Positioned(right: 8, top: 0, child: tilted(Photos.freddy, 170, 4)),
          Positioned(left: 0, top: 150, child: tilted(Photos.charlie, 110, -3)),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: KappCard(
              shadow: true,
              padding: const EdgeInsets.all(KappSpace.s12),
              child: Row(
                children: [
                  Photo(mari.avatar, size: 36, radius: 10),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.t('onboarding.inviteTitle', {
                            'who': context.t('common.ownerAndDog', {
                              'owner': mari.name,
                              'dog': app.dog(mari.dogId).name,
                            }),
                          }),
                          style: KappText.label.copyWith(color: c.text),
                        ),
                        Text(
                          '${park.name} · ${context.t('common.todayAt', {'time': context.format.time(DateTime(today.year, today.month, today.day, 17))})}',
                          style: KappText.caption.copyWith(color: c.muted),
                        ),
                      ],
                    ),
                  ),
                  KappButton(
                    label: context.t('onboarding.inviteAccept'),
                    onPressed: null, // only an example invite in the intro: disabled, not tappable
                    expand: false,
                    small: true,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
