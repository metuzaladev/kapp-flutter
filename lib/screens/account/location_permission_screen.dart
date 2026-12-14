import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../widgets/buttons.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/onboarding.dart';
import '../../widgets/screen.dart';

/// Figma "Permissions / Location": explains why the app asks for the location.
///
/// The demo app does not read the real GPS position; the choice is stored in AppState and
/// can be changed later in Settings → Asukoht.
class LocationPermissionScreen extends StatelessWidget {
  const LocationPermissionScreen({super.key});

  void _choose(BuildContext context, {required bool allow}) {
    context.read<AppState>().allowLocation(allow);
    context.go(allow ? Routes.home : Routes.locationSettings);
  }

  @override
  Widget build(BuildContext context) {
    return KappScreen(
      title: context.t('locationPermission.title'),
      subtitle: context.t('locationPermission.subtitle'),
      children: [
        const DogMapPreview(),
        FeatureRow(
          icon: KappIcons.mapPin,
          title: context.t('locationPermission.nearestTitle'),
          body: context.t('locationPermission.nearestBody'),
        ),
        FeatureRow(
          icon: KappIcons.users,
          title: context.t('locationPermission.friendsTitle'),
          body: context.t('locationPermission.friendsBody'),
        ),
        FeatureRow(
          icon: KappIcons.shield,
          title: context.t('locationPermission.privateTitle'),
          body: context.t('locationPermission.privateBody'),
        ),
      ],
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          KappButton(label: context.t('locationPermission.allow'), onPressed: () => _choose(context, allow: true)),
          KappLink(
            label: context.t('locationPermission.chooseRegion'),
            center: true,
            onPressed: () => _choose(context, allow: false),
          ),
        ],
      ),
    );
  }
}
