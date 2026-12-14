import 'package:flutter/painting.dart';

/// Figma text styles ("Typography/*"). Headings use Manrope, everything else DM Sans.
///
/// The styles have no colour: text gets the main text colour from the theme, and
/// secondary text sets it explicitly, e.g. `KappText.caption.copyWith(color: context.colors.muted)`.
abstract final class KappText {
  static const _manrope = 'Manrope';
  static const _dmSans = 'DM Sans';

  static const display = TextStyle(fontFamily: _manrope, fontWeight: FontWeight.w800, fontSize: 56, height: 64 / 56);
  static const hero = TextStyle(fontFamily: _manrope, fontWeight: FontWeight.w700, fontSize: 34, height: 41 / 34);
  static const title = TextStyle(fontFamily: _manrope, fontWeight: FontWeight.w700, fontSize: 22, height: 28 / 22);
  static const heading = TextStyle(fontFamily: _manrope, fontWeight: FontWeight.w700, fontSize: 17, height: 22 / 17);
  static const body = TextStyle(fontFamily: _dmSans, fontWeight: FontWeight.w400, fontSize: 17, height: 22 / 17);
  static const bodySmall = TextStyle(fontFamily: _dmSans, fontWeight: FontWeight.w400, fontSize: 15, height: 22 / 15);
  static const label = TextStyle(fontFamily: _dmSans, fontWeight: FontWeight.w700, fontSize: 15, height: 20 / 15);
  static const caption = TextStyle(fontFamily: _dmSans, fontWeight: FontWeight.w500, fontSize: 13, height: 18 / 13);
  static const micro = TextStyle(fontFamily: _dmSans, fontWeight: FontWeight.w500, fontSize: 11, height: 13 / 11);
}
