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
import '../../widgets/cards.dart';
import '../../widgets/chips.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';
import '../services/services_screen.dart';
import 'paw_widgets.dart';

/// Figma "Marketplace / Pood": partner services and products with Käpad discounts.
class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  /// 0 = partner shops (paws are spent here), 1 = services, 2 = products.
  int _tab = 0;
  ServiceKind? _kind;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = context.watch<AppState>();
    // Only Käpp partners give a discount, not the services the user added.
    final services = app.services.where((s) => !s.addedByUser && (_kind == null || s.kind == _kind));
    return KappScreen(
      title: context.t('shop.title'),
      subtitle: context.t('shop.subtitle'),
      children: [
        SegmentedPills(
          labels: [context.t('shop.shops'), context.t('shop.services'), context.t('shop.products')],
          selected: _tab,
          onSelected: (i) => setState(() => _tab = i),
        ),
        KappCard(
          color: c.soft,
          onTap: () => context.push(Routes.rewards),
          child: Row(
            children: [
              KappIcon(KappIcons.pawPrint, size: 28, color: c.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.t('shop.youHave', {'paws': context.plural('rewards.balanceLabel', app.points)}),
                      style: KappText.heading,
                    ),
                    Text(
                      context.t(_tab == 0 ? 'shop.spendHere' : 'shop.upTo'),
                      style: KappText.caption.copyWith(color: c.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (_tab == 0) ...[
          if (app.redemptions.isNotEmpty) ...[
            SectionHeading(context.t('shop.myCoupons')),
            for (final r in app.redemptions)
              ListRow(
                icon: KappIcons.gift,
                title: app.shopItem(r.shopId, r.itemId).name,
                subtitle: '${app.shop(r.shopId).name} · ${r.code}',
                trailing: KappTag(label: context.t('shop.showCode')),
                onTap: () => context.push(Routes.coupon(r.id)),
              ),
          ],
          SectionHeading(context.t('shop.partnerShops')),
          for (final shop in app.shops) ShopCard(shop: shop),
          InfoCard(title: context.t('shop.moreSoon'), body: context.t('shop.moreSoonBody'), icon: KappIcons.sparkles),
        ],
        if (_tab == 1) ...[
          ChipRow(
            padding: 0,
            children: [
              for (final kind in const [ServiceKind.grooming, ServiceKind.training, ServiceKind.clinic])
                KappChip(
                  label: context.t('shop.kind.${kind.name}'),
                  icon: serviceIcon(kind),
                  selected: _kind == kind,
                  onTap: () => setState(() => _kind = _kind == kind ? null : kind),
                ),
            ],
          ),
          ListRow(
            icon: KappIcons.mapPin,
            title: context.t('shop.nearbyOnMap'),
            trailing: Text(context.t('shop.openMap'), style: KappText.label.copyWith(color: c.accent)),
            onTap: () => context.go(Routes.map),
          ),
          SectionHeading(context.t('shop.popularServices')),
          for (final service in services)
            ListRow(
              photo: service.photo,
              title: service.name,
              subtitle: [
                context.t('shop.kind.${service.kind.name}'),
                service.district,
                context.t('service.from', {'price': context.format.price(service.priceFrom)}),
              ].join(' · '),
              trailing: KappTag(label: '−${service.discountPercent}%'),
              onTap: () => context.push(Routes.service(service.id)),
            ),
        ],
        if (_tab == 2) ...[
          SectionHeading(context.t('shop.partnerProducts')),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: KappSpace.s12,
            mainAxisSpacing: KappSpace.s16,
            childAspectRatio: 164 / 224,
            children: [for (final product in app.products) _ProductCard(product: product)],
          ),
        ],
      ],
    );
  }
}

/// Figma "Product Card": photo with an add button, name, price and the Käpad discount.
class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Photo(product.photo, radius: 22),
              Positioned(
                right: 8,
                top: 8,
                // There is no shopping cart yet, so the "+" button is shown disabled (dimmed and
                // not tappable) instead of pretending that something was added.
                child: Semantics(
                  button: true,
                  enabled: false,
                  label: context.t('shop.addToCart', {'product': product.name}),
                  child: Opacity(
                    opacity: 0.35,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(color: c.text, shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: KappIcon(KappIcons.plus, size: 18, color: c.surface),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(product.name, style: KappText.label, maxLines: 1, overflow: TextOverflow.ellipsis),
        Row(
          children: [
            Text(context.format.price(product.price), style: KappText.label),
            const SizedBox(width: 8),
            KappIcon(KappIcons.pawPrint, size: 14, color: c.accent),
            const SizedBox(width: 4),
            Text('−${product.discountPercent}%', style: KappText.caption.copyWith(color: c.accent)),
          ],
        ),
      ],
    );
  }
}

/// A partner shop in the list: a photo or colour banner, name, area and the cheapest item.
class ShopCard extends StatelessWidget {
  const ShopCard({super.key, required this.shop});

  final PartnerShop shop;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      child: KappCard(
        padding: EdgeInsets.zero,
        onTap: () => context.push(Routes.store(shop.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: 128, child: ShopBanner(shop: shop, radius: 16, bottomRadius: 0)),
            Padding(
              padding: const EdgeInsets.fromLTRB(KappSpace.s16, KappSpace.s12, KappSpace.s16, KappSpace.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(shop.name, style: KappText.heading)),
                      if (shop.isNew) KappTag(label: context.t('shop.new'), color: c.brand, textColor: c.onBrand),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    [
                      context.t('shops.kind.${shop.kind.name}'),
                      shop.district,
                      context.format.km(shop.distanceKm),
                    ].join(' · '),
                    style: KappText.caption.copyWith(color: c.muted),
                  ),
                  const SizedBox(height: KappSpace.s12),
                  Row(
                    children: [
                      KappTag(label: context.t('shop.fromPaws', {'paws': shop.cheapest}), icon: KappIcons.pawPrint),
                      const SizedBox(width: 8),
                      KappTag(
                        label: context.plural('shop.items', shop.items.length),
                        outlined: true,
                        textColor: c.muted,
                      ),
                      const Spacer(),
                      KappIcon(KappIcons.starFilled, size: 14, color: c.accent),
                      const SizedBox(width: 4),
                      Text(context.format.rating(shop.rating), style: KappText.label),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The shop's photo, or its colour with a big icon when there is no photo. The round
/// "logo" tile sits in the corner in both cases.
class ShopBanner extends StatelessWidget {
  const ShopBanner({super.key, required this.shop, this.radius = 24, this.bottomRadius});

  final PartnerShop shop;
  final double radius;
  final double? bottomRadius;

  @override
  Widget build(BuildContext context) {
    final color = KappColors.rewardLevels[shop.colorIndex % KappColors.rewardLevels.length];
    final top = Radius.circular(radius);
    final bottom = Radius.circular(bottomRadius ?? radius);
    return ClipRRect(
      borderRadius: BorderRadius.only(topLeft: top, topRight: top, bottomLeft: bottom, bottomRight: bottom),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (shop.photo != null)
            Image.asset(shop.photo!, fit: BoxFit.cover)
          else
            Container(
              color: color,
              alignment: const Alignment(0.75, 0),
              child: KappIcon(shop.icon, size: 88, color: KappColors.onReward.withValues(alpha: 0.18)),
            ),
          Positioned(
            left: 12,
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(color: context.colors.surface, borderRadius: BorderRadius.circular(16)),
              child: PawTile(icon: shop.icon, colorIndex: shop.colorIndex, size: 44, radius: 13),
            ),
          ),
        ],
      ),
    );
  }
}
