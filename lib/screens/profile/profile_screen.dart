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
import '../rewards/rewards_screen.dart';

/// Figma "Profile / Overview": the Profiil tab — everything that belongs to the user.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = context.watch<AppState>();
    final dogs = app.myDogs;
    final doneVisits = app.visits.length;
    return KappScreen(
      showBack: false,
      title: context.t('profile.greeting', {'name': app.profile.name}),
      subtitle: context.t('profile.subtitle', {'dog': app.myDog.name}),
      children: [
        KappCard(
          color: c.soft,
          onTap: () => context.push(Routes.editProfile),
          padding: const EdgeInsets.all(KappSpace.s16),
          child: Row(
            children: [
              KappIcon(KappIcons.user, size: 36, color: c.text),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(app.profile.name, style: KappText.heading),
                    const SizedBox(height: 2),
                    Text(
                      [
                        context.plural('profile.dogs', dogs.length),
                        context.plural('profile.visits', doneVisits),
                        context.plural('profile.friends', app.friends.length),
                      ].join(' · '),
                      style: KappText.caption.copyWith(color: c.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        ListRow(
          photo: app.myDog.photo,
          title: context.t('profile.myDogs'),
          subtitle: dogs.map((d) => d.name).join(', '),
          onTap: () => context.push(Routes.myDogs),
        ),
        ListRow(
          icon: KappIcons.calendar,
          title: context.t('profile.myVisits'),
          subtitle: context.t('profile.myVisitsBody'),
          onTap: () => context.push(Routes.visits),
        ),
        ListRow(
          icon: KappIcons.users,
          title: context.t('profile.friendsAndMessages'),
          subtitle: context.t('profile.friendsAndMessagesBody'),
          onTap: () => context.push(Routes.friends),
        ),
        ListRow(
          icon: KappIcons.pawPrint,
          title: context.t('profile.paws'),
          subtitle:
              '${context.plural('rewards.balanceLabel', app.points)} · ${context.t(currentLevel(app.points).nameKey)}',
          onTap: () => context.push(Routes.rewards),
        ),
        ListRow(
          icon: KappIcons.store,
          title: context.t('profile.shop'),
          subtitle: context.t('profile.shopBody'),
          onTap: () => context.push(Routes.shop),
        ),
        ListRow(
          icon: KappIcons.scissors,
          title: context.t('profile.bookings'),
          subtitle: context.t('profile.bookingsBody'),
          onTap: () => context.push(Routes.bookings),
        ),
        ListRow(
          icon: KappIcons.heart,
          title: context.t('profile.favorites'),
          subtitle: context.t('profile.favoritesBody'),
          onTap: () => context.push(Routes.favorites),
        ),
        ListRow(
          icon: KappIcons.circleHelp,
          title: context.t('profile.demo'),
          subtitle: context.t('profile.demoBody'),
          onTap: () => context.push(Routes.demoGuide),
        ),
        ListRow(
          icon: KappIcons.settings,
          title: context.t('profile.settings'),
          subtitle: context.t('profile.settingsBody'),
          onTap: () => context.push(Routes.settings),
        ),
      ],
    );
  }
}
