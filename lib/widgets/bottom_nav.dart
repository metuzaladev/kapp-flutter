import 'package:flutter/material.dart';

import '../l10n/translations.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';
import 'kapp_icon.dart';

/// The four tabs of the app, in the order of the Figma "Bottom Navigation".
enum AppTab {
  home('/home', KappIcons.house, 'tabs.home'),
  map('/map', KappIcons.map, 'tabs.map'),
  notifications('/notifications', KappIcons.bell, 'tabs.notifications'),
  profile('/profile', KappIcons.user, 'tabs.profile');

  const AppTab(this.path, this.icon, this.labelKey);

  final String path;
  final String icon;
  final String labelKey;
}

/// Figma "Bottom Navigation": a floating white bar; the active tab has a tinted
/// indicator behind its icon and a bold label.
class KappBottomNav extends StatelessWidget {
  const KappBottomNav({super.key, required this.current, required this.onSelect});

  final AppTab current;
  final ValueChanged<AppTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 8),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12),
        height: 64,
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: const BorderRadius.all(Radius.circular(24)),
          border: Border.all(color: c.border),
          boxShadow: [BoxShadow(color: c.shadow, offset: const Offset(0, -2), blurRadius: 18)],
        ),
        child: Row(
          children: [
            for (final tab in AppTab.values)
              Expanded(
                child: _NavItem(tab: tab, active: tab == current, onTap: () => onSelect(tab)),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.tab, required this.active, required this.onTap});

  final AppTab tab;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = active ? c.accent : c.muted;
    return Semantics(
      button: true,
      selected: active,
      label: context.t(tab.labelKey),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 52,
              height: 30,
              decoration: BoxDecoration(
                color: active ? c.tint : Colors.transparent,
                borderRadius: BorderRadius.circular(15),
              ),
              alignment: Alignment.center,
              child: KappIcon(tab.icon, size: 22, color: color),
            ),
            const SizedBox(height: 3),
            Text(
              context.t(tab.labelKey),
              style: KappText.micro.copyWith(
                fontSize: 12,
                color: color,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
