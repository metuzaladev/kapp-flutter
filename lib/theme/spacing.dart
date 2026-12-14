import 'package:flutter/widgets.dart';

/// Spacing scale from the Figma "Dimensions" collection (space/*).
abstract final class KappSpace {
  static const s4 = 4.0;
  static const s8 = 8.0;
  static const s12 = 12.0;
  static const s16 = 16.0;
  static const s20 = 20.0;
  static const s24 = 24.0;
  static const s32 = 32.0;
  static const s40 = 40.0;
  static const s48 = 48.0;

  /// Left and right padding of every screen.
  static const screen = s24;
}

/// Corner radii from the Figma "Dimensions" collection (radius/*).
abstract final class KappRadius {
  static const r12 = Radius.circular(12);
  static const r16 = Radius.circular(16);
  static const r24 = Radius.circular(24);
  static const r28 = Radius.circular(28);
  static const pill = Radius.circular(999);

  static const small = BorderRadius.all(r12);
  static const card = BorderRadius.all(r16);
  static const large = BorderRadius.all(r24);
  static const round = BorderRadius.all(pill);

  /// Top corners of a bottom sheet.
  static const sheet = BorderRadius.vertical(top: r28);
}
