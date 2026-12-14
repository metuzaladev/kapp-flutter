import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../l10n/format.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/text_styles.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';
import 'paw_widgets.dart';

/// The coupon the user got for paws: a big code to show at the shop's till.
class CouponScreen extends StatelessWidget {
  const CouponScreen({super.key, required this.redemptionId});

  final String redemptionId;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = context.watch<AppState>();
    final redemption = app.redemption(redemptionId);
    final shop = app.shop(redemption.shopId);
    final item = app.shopItem(redemption.shopId, redemption.itemId);
    return KappScreen(
      title: context.t('coupon.title'),
      subtitle: context.t('coupon.subtitle', {'shop': shop.name}),
      children: [
        Container(
          padding: const EdgeInsets.all(KappSpace.s24),
          decoration: BoxDecoration(color: c.brand, borderRadius: KappRadius.large),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: c.onBrand, borderRadius: BorderRadius.circular(20)),
                child: PawTile(icon: item.icon, colorIndex: shop.colorIndex, size: 64, radius: 16),
              ),
              const SizedBox(height: KappSpace.s16),
              Text(
                item.name,
                style: KappText.title.copyWith(color: c.onBrand),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(shop.name, style: KappText.caption.copyWith(color: c.onBrand.withValues(alpha: 0.85))),
              const SizedBox(height: KappSpace.s20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: KappSpace.s16),
                decoration: BoxDecoration(color: c.onBrand, borderRadius: KappRadius.card),
                alignment: Alignment.center,
                child: Column(
                  children: [
                    Text(context.t('coupon.code'), style: KappText.caption.copyWith(color: KappColors.light.muted)),
                    const SizedBox(height: 4),
                    Text(
                      redemption.code,
                      style: KappText.hero.copyWith(color: KappColors.light.brand, letterSpacing: 2),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: KappSpace.s12),
              Text(
                context.t('coupon.validUntil', {'date': context.format.dayMonth(redemption.validUntil)}),
                style: KappText.caption.copyWith(color: c.onBrand),
              ),
            ],
          ),
        ),
        ListRow(
          icon: KappIcons.mapPin,
          title: shop.name,
          subtitle: '${shop.address} · ${shop.hours}',
          onTap: () => context.push(Routes.store(shop.id)),
        ),
        InfoCard(title: context.t('coupon.howTitle'), body: context.t('coupon.howBody'), icon: KappIcons.info),
        KappButton(
          label: context.t('coupon.backToShops'),
          style: ButtonStyleKind.secondary,
          onPressed: () => context.go(Routes.shop),
        ),
      ],
    );
  }
}
