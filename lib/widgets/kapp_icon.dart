import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// A Lucide icon from `assets/icons`, the same icon set as in Figma.
///
/// Usage: `KappIcon(KappIcons.pawPrint, size: 20, color: context.colors.accent)`.
/// Without a colour the icon uses the current text colour.
class KappIcon extends StatelessWidget {
  const KappIcon(this.name, {super.key, this.size = 24, this.color});

  final String name;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? DefaultTextStyle.of(context).style.color!;
    return SvgPicture.asset(
      'assets/icons/$name.svg',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
    );
  }
}

/// Names of the icon files, so that a typo is a compile error instead of a missing icon.
abstract final class KappIcons {
  static const apple = 'apple';
  static const arrowLeft = 'arrow-left';
  static const arrowRight = 'arrow-right';
  static const bell = 'bell';
  static const bone = 'bone';
  static const bookmark = 'bookmark';
  static const bookmarkFilled = 'bookmark-filled';
  static const calendar = 'calendar';
  static const camera = 'camera';
  static const check = 'check';
  static const chevronDown = 'chevron-down';
  static const chevronRight = 'chevron-right';
  static const circleCheck = 'circle-check';
  static const circleHelp = 'circle-help';
  static const clock = 'clock';
  static const coffee = 'coffee';
  static const cookie = 'cookie';
  static const dog = 'dog';
  static const droplet = 'droplet';
  static const eye = 'eye';
  static const fence = 'fence';
  static const flag = 'flag';
  static const flame = 'flame';
  static const footprints = 'footprints';
  static const gift = 'gift';
  static const globe = 'globe';
  static const heart = 'heart';
  static const heartFilled = 'heart-filled';
  static const house = 'house';
  static const image = 'image';
  static const info = 'info';
  static const layers = 'layers';
  static const list = 'list';
  static const locate = 'locate-fixed';
  static const lock = 'lock';
  static const mail = 'mail';
  static const map = 'map';
  static const mapPin = 'map-pin';
  static const messageCircle = 'message-circle';
  static const navigation = 'navigation';
  static const pawPrint = 'paw-print';
  static const plus = 'plus';
  static const scissors = 'scissors';
  static const search = 'search';
  static const settings = 'settings';
  static const share = 'share';
  static const shield = 'shield';
  static const shoppingBag = 'shopping-bag';
  static const sliders = 'sliders-horizontal';
  static const sparkles = 'sparkles';
  static const star = 'star';
  static const starFilled = 'star-filled';
  static const stethoscope = 'stethoscope';
  static const store = 'store';
  static const syringe = 'syringe';
  static const trash = 'trash-2';
  static const trees = 'trees';
  static const triangleAlert = 'triangle-alert';
  static const trophy = 'trophy';
  static const user = 'user';
  static const userCheck = 'user-check';
  static const userPlus = 'user-plus';
  static const users = 'users';
  static const waves = 'waves';
  static const x = 'x';
}
