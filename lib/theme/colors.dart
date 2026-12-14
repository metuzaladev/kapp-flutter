import 'package:flutter/material.dart';

/// Every colour used in the app, in one place.
///
/// The values come from the Figma variables (collections "Primitives", "Color" and the
/// "Royal" mode of "Accent"). There is one palette for the light and one for the dark
/// appearance. Widgets read the active palette with `context.colors`, for example
/// `context.colors.brand`.
///
/// To give the app another brand colour, change `brand`, `accent`, `soft` and `tint` in
/// both palettes below — nothing else in the code uses hex values.
@immutable
class KappColors extends ThemeExtension<KappColors> {
  const KappColors({
    required this.brand,
    required this.onBrand,
    required this.accent,
    required this.soft,
    required this.tint,
    required this.background,
    required this.surface,
    required this.text,
    required this.muted,
    required this.border,
    required this.scrim,
    required this.shadow,
    required this.danger,
    required this.dangerSoft,
    required this.appleButton,
    required this.onAppleButton,
    required this.mapPark,
    required this.mapCafe,
    required this.mapBeach,
    required this.mapService,
    required this.mapVet,
    required this.mapPinInk,
    required this.mapPaper,
    required this.mapInk,
    required this.mapOriginalColors,
  });

  // Accent (brand) colour and its lighter shades.
  final Color brand; // buttons, selected chips
  final Color onBrand; // text and icons on top of [brand]
  final Color accent; // links, active labels, icons
  final Color soft; // tinted cards, badges, unselected chips
  final Color tint; // tab bar indicator

  // Neutrals.
  final Color background; // screen background
  final Color surface; // cards, inputs, sheets
  final Color text; // main text
  final Color muted; // secondary text
  final Color border; // hairlines and outlines
  final Color scrim; // dimmed map behind a bottom sheet
  final Color shadow; // soft shadow under floating elements

  // Feedback.
  final Color danger;
  final Color dangerSoft;

  // Sign in with Apple button (Apple's guidelines: black on light, white on dark).
  final Color appleButton;
  final Color onAppleButton;

  // Map place categories (Figma "map/*").
  final Color mapPark;
  final Color mapCafe;
  final Color mapBeach;
  final Color mapService;
  final Color mapVet;
  final Color mapPinInk; // icon colour inside a map pin

  // The OpenStreetMap background map is recoloured to fit the app (see widgets/map.dart):
  // its white becomes [mapPaper], its black [mapInk] and the greys something in between.
  final Color mapPaper;
  final Color mapInk;
  final double mapOriginalColors; // 0…1: how much of the map's own green and blue stays

  static const light = KappColors(
    brand: Color(0xFF1C44C8),
    onBrand: Color(0xFFFFFFFF),
    accent: Color(0xFF1C44C8),
    soft: Color(0xFFEAF0FC),
    tint: Color(0xFFDCE5FA),
    background: Color(0xFFF3F6FC),
    surface: Color(0xFFFFFFFF),
    text: Color(0xFF111A33),
    muted: Color(0xFF4E5970),
    border: Color(0xFFD8E0EE),
    scrim: Color(0x6B111A33),
    shadow: Color(0x24111A33),
    danger: Color(0xFFAD4C42),
    dangerSoft: Color(0xFFFAE3DE),
    appleButton: Color(0xFF000000),
    onAppleButton: Color(0xFFFFFFFF),
    mapPark: Color(0xFF1C44C8),
    mapCafe: Color(0xFFC8743F),
    mapBeach: Color(0xFF3E7CB1),
    mapService: Color(0xFFB5532A),
    mapVet: Color(0xFFB4564B),
    mapPinInk: Color(0xFFFFFFFF),
    mapPaper: Color(0xFFF7F9FE),
    mapInk: Color(0xFF4E5970),
    mapOriginalColors: 0.3,
  );

  static const dark = KappColors(
    brand: Color(0xFF1C44C8),
    onBrand: Color(0xFFFFFFFF),
    accent: Color(0xFF8EA6F2),
    soft: Color(0xFF18213D),
    tint: Color(0xFF263C8F),
    background: Color(0xFF0D1428),
    surface: Color(0xFF161F38),
    text: Color(0xFFEBF0F9),
    muted: Color(0xFF98A3B8),
    border: Color(0xFF26304A),
    scrim: Color(0x99000000),
    shadow: Color(0x66000000),
    danger: Color(0xFFEE9A90),
    dangerSoft: Color(0xFF4A2420),
    appleButton: Color(0xFFFFFFFF),
    onAppleButton: Color(0xFF000000),
    mapPark: Color(0xFF8EA6F2),
    mapCafe: Color(0xFFF0A27E),
    mapBeach: Color(0xFF8EC5F0),
    mapService: Color(0xFFE07A4F),
    mapVet: Color(0xFFEE9A90),
    mapPinInk: Color(0xFF0D1428),
    mapPaper: Color(0xFF111A33),
    mapInk: Color(0xFFB4BED3),
    mapOriginalColors: 0,
  );

  /// Reward level colours on the Käpad screen (Figma "reward/1…5"), the same in both modes.
  static const rewardLevels = [
    Color(0xFFF6C9A8),
    Color(0xFFF0A27E),
    Color(0xFFE58A8A),
    Color(0xFFB9A3E8),
    Color(0xFF8EC5F0),
  ];

  /// Text and icons on top of a reward colour: dark ink on the light pastels, in both modes.
  static const onReward = Color(0xFF111A33);

  // ThemeExtension needs these two methods. The palette is never copied and switching
  // between light and dark happens without an animation, so they stay minimal.
  @override
  KappColors copyWith() => this;

  @override
  KappColors lerp(KappColors? other, double t) => t < 0.5 || other == null ? this : other;
}

/// Short access to the active palette: `context.colors.brand`.
extension KappColorsContext on BuildContext {
  KappColors get colors => Theme.of(this).extension<KappColors>()!;
}
