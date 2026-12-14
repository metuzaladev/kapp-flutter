import 'package:flutter/material.dart';

import '../l10n/format.dart';
import '../l10n/translations.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/text_styles.dart';
import 'buttons.dart';
import 'kapp_icon.dart';

/// Figma "Points Badge": the user's Käpad balance, e.g. "🐾 320".
class PointsBadge extends StatelessWidget {
  const PointsBadge({super.key, required this.points, this.onTap});

  final int points;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: onTap != null,
      label: context.plural('rewards.balanceLabel', points),
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
          decoration: BoxDecoration(color: c.soft, borderRadius: KappRadius.round),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              KappIcon(KappIcons.pawPrint, size: 18, color: c.accent),
              const SizedBox(width: 6),
              Text(context.format.number(points), style: KappText.label.copyWith(color: c.accent)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Figma "Search Bar" on the map: a white search pill with the Käpad balance and a round
/// filter button that shows how many filters are on.
class MapSearchBar extends StatelessWidget {
  const MapSearchBar({
    super.key,
    required this.points,
    required this.filterCount,
    required this.onSearch,
    required this.onPoints,
    required this.onFilters,
  });

  final int points;
  final int filterCount;
  final VoidCallback onSearch;
  final VoidCallback onPoints;
  final VoidCallback onFilters;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: onSearch,
            child: Container(
              height: 52,
              padding: const EdgeInsets.only(left: 18, right: 8),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: KappRadius.round,
                boxShadow: [BoxShadow(color: c.shadow, offset: const Offset(0, 6), blurRadius: 20)],
              ),
              child: Row(
                children: [
                  KappIcon(KappIcons.search, size: 20, color: c.accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(context.t('map.search'), style: KappText.body.copyWith(color: c.muted)),
                  ),
                  PointsBadge(points: points, onTap: onPoints),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        KappRoundButton(
          icon: KappIcons.sliders,
          tooltip: context.t('map.filters'),
          onPressed: onFilters,
          badge: filterCount,
        ),
      ],
    );
  }
}

/// A small rounded tag, e.g. "−15%", "Kohvik" or "Koerad sees".
class KappTag extends StatelessWidget {
  const KappTag({super.key, required this.label, this.icon, this.color, this.textColor, this.outlined = false});

  final String label;
  final String? icon;
  final Color? color;
  final Color? textColor;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = textColor ?? c.accent;
    return Container(
      padding: EdgeInsets.fromLTRB(icon == null ? 10 : 8, 5, 10, 5),
      decoration: BoxDecoration(
        color: color ?? (outlined ? c.background : c.soft),
        borderRadius: KappRadius.round,
        border: outlined ? Border.all(color: c.border) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[KappIcon(icon!, size: 14, color: fg), const SizedBox(width: 4)],
          Text(label, style: KappText.caption.copyWith(color: fg)),
        ],
      ),
    );
  }
}

/// A round white handle at the top of a bottom sheet.
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 44,
        height: 5,
        decoration: BoxDecoration(color: context.colors.border, borderRadius: KappRadius.round),
      ),
    );
  }
}

/// Opens a Figma-style bottom sheet (white, rounded top, handle, dimmed background).
Future<T?> showKappSheet<T>(BuildContext context, WidgetBuilder builder) {
  final c = context.colors;
  return showModalBottomSheet<T>(
    context: context,
    // Above the bottom navigation, like the sheets in Figma.
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: c.surface,
    barrierColor: c.scrim,
    shape: const RoundedRectangleBorder(borderRadius: KappRadius.sheet),
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: builder(context),
    ),
  );
}
