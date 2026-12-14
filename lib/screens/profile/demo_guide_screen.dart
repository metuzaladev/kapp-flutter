import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/text_styles.dart';
import '../../widgets/cards.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// "Demo juhend": a short tour for a teacher or anyone trying the app for the first time.
/// Every step opens the screen it talks about. All data in the app is sample data.
class DemoGuideScreen extends StatelessWidget {
  const DemoGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = context.watch<AppState>();
    final steps = [
      (key: 'home', icon: KappIcons.house, route: Routes.home),
      (key: 'checkIn', icon: KappIcons.mapPin, route: Routes.checkIn(app.nearestPark.id)),
      (key: 'map', icon: KappIcons.map, route: Routes.map),
      (key: 'dog', icon: KappIcons.dog, route: Routes.dog(app.myDog.id)),
      (key: 'friends', icon: KappIcons.users, route: Routes.friends),
      (key: 'earn', icon: KappIcons.pawPrint, route: Routes.earn),
      (key: 'shops', icon: KappIcons.store, route: Routes.shop),
      (key: 'book', icon: KappIcons.scissors, route: Routes.services),
      (key: 'settings', icon: KappIcons.settings, route: Routes.settings),
    ];
    return KappScreen(
      title: context.t('demo.title'),
      subtitle: context.t('demo.subtitle'),
      gap: KappSpace.s12,
      children: [
        Container(
          padding: const EdgeInsets.all(KappSpace.s20),
          decoration: BoxDecoration(color: c.brand, borderRadius: KappRadius.large),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.t('demo.accountTitle'), style: KappText.heading.copyWith(color: c.onBrand)),
              const SizedBox(height: KappSpace.s8),
              Text(
                context.t('demo.accountBody', {
                  'name': app.profile.name,
                  'dog': app.myDog.name,
                  'paws': app.points,
                  'friends': app.friends.length,
                }),
                style: KappText.bodySmall.copyWith(color: c.onBrand),
              ),
            ],
          ),
        ),
        const SizedBox(height: KappSpace.s4),
        SectionHeading(context.t('demo.tryThis')),
        for (var i = 0; i < steps.length; i++)
          KappCard(
            onTap: () => const [Routes.home, Routes.map].contains(steps[i].route)
                ? context.go(steps[i].route)
                : context.push(steps[i].route),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(color: c.soft, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: Text('${i + 1}', style: KappText.label.copyWith(color: c.accent)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          KappIcon(steps[i].icon, size: 16, color: c.accent),
                          const SizedBox(width: 6),
                          Expanded(child: Text(context.t('demo.step.${steps[i].key}.title'), style: KappText.label)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.t('demo.step.${steps[i].key}.body'),
                        style: KappText.caption.copyWith(color: c.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                KappIcon(KappIcons.chevronRight, size: 18, color: c.accent),
              ],
            ),
          ),
        const SizedBox(height: KappSpace.s4),
        InfoCard(title: context.t('demo.noteTitle'), body: context.t('demo.noteBody'), icon: KappIcons.info),
      ],
    );
  }
}
