import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../l10n/format.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/text_styles.dart';
import '../../widgets/badges.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';
import 'paw_widgets.dart';
import 'shop_screen.dart';

/// A partner shop: where it is, when it is open and what it gives for paws.
class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key, required this.shopId});

  final String shopId;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = context.watch<AppState>();
    final shop = app.shop(shopId);
    return KappScreen(
      title: shop.name,
      subtitle: '${context.t('shops.kind.${shop.kind.name}')} · ${shop.district}',
      children: [
        SizedBox(height: 168, child: ShopBanner(shop: shop)),
        Text(shop.description, style: KappText.body.copyWith(color: c.muted)),
        GroupCard(
          children: [
            _InfoLine(icon: KappIcons.mapPin, text: '${shop.address} · ${context.format.km(shop.distanceKm)}'),
            _InfoLine(icon: KappIcons.clock, text: shop.hours),
            _InfoLine(
              icon: KappIcons.starFilled,
              text: context.t('shops.rating', {'rating': context.format.rating(shop.rating)}),
            ),
          ],
        ),
        KappCard(
          color: c.soft,
          child: Row(
            children: [
              KappIcon(KappIcons.pawPrint, size: 24, color: c.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.t('shop.youHave', {'paws': context.plural('rewards.balanceLabel', app.points)}),
                  style: KappText.label,
                ),
              ),
              KappLink(label: context.t('shops.earnMore'), onPressed: () => context.push(Routes.earn)),
            ],
          ),
        ),
        SectionHeading(context.t('shops.forPaws')),
        for (final item in shop.items) _ItemCard(shop: shop, item: item),
        InfoCard(title: context.t('shops.howTitle'), body: context.t('shops.howBody'), icon: KappIcons.info),
      ],
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.text});

  final String icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: KappSpace.s16, vertical: KappSpace.s12),
      child: Row(
        children: [
          KappIcon(icon, size: 18, color: c.accent),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: KappText.bodySmall)),
        ],
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.shop, required this.item});

  final PartnerShop shop;
  final ShopItem item;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = context.watch<AppState>();
    final missing = item.pawPrice - app.points;
    return KappCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PawTile(icon: item.icon, colorIndex: shop.colorIndex),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name, style: KappText.label),
                    const SizedBox(height: 2),
                    Text(item.description, style: KappText.caption.copyWith(color: c.muted)),
                    const SizedBox(height: 4),
                    Text(
                      context.t('shops.worth', {'price': context.format.price(item.worth)}),
                      style: KappText.caption.copyWith(color: c.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: KappSpace.s12),
          Row(
            children: [
              KappTag(label: context.plural('rewards.balanceLabel', item.pawPrice), icon: KappIcons.pawPrint),
              const Spacer(),
              if (missing > 0)
                Text(context.t('shops.missing', {'paws': missing}), style: KappText.caption.copyWith(color: c.muted))
              else
                KappButton(
                  label: context.t('shops.redeem'),
                  small: true,
                  expand: false,
                  onPressed: () => _confirm(context),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _confirm(BuildContext context) {
    final app = context.read<AppState>();
    showKappSheet<void>(
      context,
      (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(KappSpace.screen, 10, KappSpace.screen, KappSpace.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: spaced([
              const SheetHandle(),
              Row(
                children: [
                  PawTile(icon: item.icon, colorIndex: shop.colorIndex),
                  const SizedBox(width: 12),
                  Expanded(child: Text(context.t('shops.confirmTitle', {'item': item.name}), style: KappText.title)),
                ],
              ),
              Text(
                context.t('shops.confirmBody', {
                  'paws': context.plural('rewards.balanceLabel', item.pawPrice),
                  'shop': shop.name,
                  'left': context.plural('rewards.balanceLabel', app.points - item.pawPrice),
                }),
                style: KappText.body.copyWith(color: context.colors.muted),
              ),
              KappButton(
                label: context.t('shops.confirm'),
                icon: KappIcons.pawPrint,
                onPressed: () {
                  final redemption = app.redeem(shop.id, item.id);
                  Navigator.of(sheetContext).pop();
                  if (redemption != null) context.push(Routes.coupon(redemption.id));
                },
              ),
              KappButton(
                label: context.t('shops.cancel'),
                style: ButtonStyleKind.tertiary,
                onPressed: () => Navigator.of(sheetContext).pop(),
              ),
            ], KappSpace.s12),
          ),
        ),
      ),
    );
  }
}
