import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../l10n/translations.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/text_styles.dart';
import 'buttons.dart';

/// The layout every Figma screen shares:
///
/// paw pattern background → header (back button, title, subtitle) → scrolling content with
/// 24 px side padding and 16 px between blocks → optional fixed button area at the bottom.
///
/// Screens inside the tab shell get the bottom navigation from AppShell, so they only pass
/// their content here.
class KappScreen extends StatelessWidget {
  const KappScreen({
    super.key,
    this.title,
    this.subtitle,
    this.eyebrow,
    this.showBack = true,
    this.headerTrailing,
    this.children = const [],
    this.bottom,
    this.gap = KappSpace.s16,
    this.onBack,
  });

  final String? title;
  final String? subtitle;

  /// Small label above the title (the "käpp" word on the home screen).
  final String? eyebrow;
  final bool showBack;
  final Widget? headerTrailing;
  final List<Widget> children;

  /// Buttons that stay visible at the bottom while the content scrolls.
  final Widget? bottom;
  final double gap;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: context.colors.background,
      body: PawBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ScreenHeader(
                title: title,
                subtitle: subtitle,
                eyebrow: eyebrow,
                showBack: showBack,
                trailing: headerTrailing,
                onBack: onBack,
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    KappSpace.screen,
                    KappSpace.s4,
                    KappSpace.screen,
                    KappSpace.s24 + (bottom == null ? bottomInset : 0),
                  ),
                  children: spaced(children, gap),
                ),
              ),
              if (bottom != null)
                Padding(
                  padding: EdgeInsets.fromLTRB(KappSpace.screen, KappSpace.s8, KappSpace.screen, bottomInset + 12),
                  child: bottom,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Figma "Screen Header": back button and the optional "käpp" label, title and subtitle.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    this.title,
    this.subtitle,
    this.eyebrow,
    this.showBack = true,
    this.trailing,
    this.onBack,
  });

  final String? title;
  final String? subtitle;
  final String? eyebrow;
  final bool showBack;
  final Widget? trailing;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hasNavRow = showBack || eyebrow != null || trailing != null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(KappSpace.screen, KappSpace.s8, KappSpace.screen, KappSpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasNavRow)
            SizedBox(
              height: 48,
              child: Row(
                children: [
                  if (showBack) KappBackButton(onPressed: onBack ?? () => _goBack(context)),
                  if (!showBack && eyebrow != null) Text(eyebrow!, style: KappText.label.copyWith(color: c.muted)),
                  const Spacer(),
                  if (trailing != null) trailing!,
                ],
              ),
            ),
          if (title != null) ...[
            const SizedBox(height: KappSpace.s8),
            Text(title!, style: KappText.title.copyWith(color: c.text)),
          ],
          if (subtitle != null) ...[
            const SizedBox(height: KappSpace.s8),
            Text(subtitle!, style: KappText.body.copyWith(color: c.muted)),
          ],
        ],
      ),
    );
  }

  /// Back to the previous screen, or home when the screen was opened directly.
  static void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }
}

/// The light paw pattern behind every screen (Figma "Background / Paws").
class PawBackground extends StatelessWidget {
  const PawBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: ExcludeSemantics(
            child: SvgPicture.asset(
              'assets/images/paw-pattern.svg',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              colorFilter: ColorFilter.mode(context.colors.border.withValues(alpha: 0.55), BlendMode.srcIn),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// Puts [gap] pixels between the widgets of a column or list.
List<Widget> spaced(List<Widget> children, double gap) => [
  for (var i = 0; i < children.length; i++) ...[if (i > 0) SizedBox(height: gap), children[i]],
];

/// Shows a short confirmation at the bottom of the screen.
void showDone(BuildContext context, String key) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(context.t(key))));
}
