import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/text_styles.dart';
import '../../widgets/badges.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/chips.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Opens Figma "Explore / Filters" as a sheet over the map or the park list.
Future<void> showFiltersSheet(BuildContext context) => showKappSheet(context, (_) => const FiltersSheet());

/// The park filters: dog size, park features and distance.
class FiltersSheet extends StatelessWidget {
  const FiltersSheet({super.key});

  static const _distances = [1, 5, 10];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = context.watch<AppState>();
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(KappSpace.screen, 10, KappSpace.screen, KappSpace.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: spaced([
            const SheetHandle(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.t('filters.title'), style: KappText.title.copyWith(fontSize: 26, height: 32 / 26)),
                      const SizedBox(height: 6),
                      Text(context.t('filters.subtitle'), style: KappText.bodySmall.copyWith(color: c.muted)),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: KappIcon(KappIcons.x, size: 26, color: c.accent),
                ),
              ],
            ),
            Text(context.t('filters.dogSize'), style: KappText.heading),
            ChipRow(
              padding: 0,
              children: [
                for (final size in DogSize.values)
                  KappChip(
                    label: context.t('filters.size.${size.name}'),
                    icon: KappIcons.dog,
                    selected: app.filterSizes.contains(size),
                    onTap: () {
                      final sizes = {...app.filterSizes};
                      if (!sizes.remove(size)) sizes.add(size);
                      app.setFilters(sizes: sizes);
                    },
                  ),
              ],
            ),
            Text(context.t('filters.features'), style: KappText.heading),
            GroupCard(
              children: [
                _SwitchRow(
                  label: context.t('filters.smallDogArea'),
                  value: app.filterSmallDogArea,
                  onChanged: (v) => app.setFilters(smallDogArea: v),
                ),
                _SwitchRow(
                  label: context.t('filters.swimming'),
                  value: app.filterSwimming,
                  onChanged: (v) => app.setFilters(swimming: v),
                ),
                _SwitchRow(
                  label: context.t('filters.lit'),
                  value: app.filterLit,
                  onChanged: (v) => app.setFilters(lit: v),
                ),
              ],
            ),
            Text(context.t('filters.distance'), style: KappText.heading),
            ChoiceChips<int>(
              values: _distances,
              selected: app.filterDistanceKm,
              label: (km) => '$km km',
              icon: (_) => KappIcons.mapPin,
              onSelected: (km) => app.setFilters(distanceKm: km),
            ),
            KappButton(
              label: context.t('filters.showParks'),
              onPressed: () {
                Navigator.of(context).pop();
                context.push(Routes.parkList);
              },
            ),
            KappLink(label: context.t('filters.clear'), center: true, onPressed: app.clearFilters),
          ], KappSpace.s16),
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({required this.label, required this.value, required this.onChanged});

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GroupRow(
      label: label,
      onTap: () => onChanged(!value),
      trailing: Switch.adaptive(value: value, onChanged: onChanged, activeTrackColor: context.colors.brand),
    );
  }
}
