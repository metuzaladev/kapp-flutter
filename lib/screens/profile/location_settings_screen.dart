import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../theme/text_styles.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/chips.dart';
import '../../widgets/inputs.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Figma "Settings / Location": whether to use the location, the region and the search radius.
class LocationSettingsScreen extends StatefulWidget {
  const LocationSettingsScreen({super.key});

  @override
  State<LocationSettingsScreen> createState() => _LocationSettingsScreenState();
}

class _LocationSettingsScreenState extends State<LocationSettingsScreen> {
  final _region = TextEditingController();
  late bool _useLocation;
  late int _radius;
  bool _filled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) return;
    final app = context.read<AppState>();
    _useLocation = app.useMyLocation;
    _radius = app.searchRadiusKm;
    _region.text = app.preferredRegion;
    _filled = true;
  }

  @override
  void dispose() {
    _region.dispose();
    super.dispose();
  }

  void _save() {
    context.read<AppState>().setLocationPrefs(
      useLocation: _useLocation,
      region: _region.text.trim().isEmpty ? 'Tallinn' : _region.text.trim(),
      radiusKm: _radius,
    );
    showDone(context, 'common.saved');
    // Opened from the location permission screen there is nothing to go back to.
    context.canPop() ? context.pop() : context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    return KappScreen(
      title: context.t('locationSettings.title'),
      subtitle: context.t('locationSettings.subtitle'),
      children: [
        ToggleRow(
          label: context.t('locationSettings.useMyLocation'),
          value: _useLocation,
          onChanged: (v) => setState(() => _useLocation = v),
        ),
        KappTextField(label: context.t('locationSettings.region'), controller: _region),
        Text(context.t('locationSettings.radius'), style: KappText.heading),
        ChoiceChips<int>(
          values: const [1, 5, 10],
          selected: _radius,
          label: (km) => '$km km',
          icon: (_) => KappIcons.mapPin,
          onSelected: (km) => setState(() => _radius = km),
        ),
        InfoCard(title: context.t('locationSettings.onlyWhenTitle'), body: context.t('locationSettings.onlyWhenBody')),
      ],
      bottom: KappButton(label: context.t('locationSettings.save'), onPressed: _save),
    );
  }
}
