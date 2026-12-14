import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/app_scope.dart';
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

/// Figma "Marketplace / Pood": partner services and products with Käpad discounts.
class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  bool _products = false;
  ServiceKind? _kind;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = AppScope.of(context);
    // Only Käpp partners give a discount, not the services the user added.
    final services = app.services.where((s) => !s.addedByUser && (_kind == null || s.kind == _kind));
    return KappScreen(
      title: context.t('shop.title'),
      subtitle: context.t('shop.subtitle'),
      children: [
        SegmentedPills(
          labels: [context.t('shop.services'), context.t('shop.products')],
          selected: _products ? 1 : 0,
          onSelected: (i) => setState(() => _products = i == 1),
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
                    Text(context.t('shop.upTo'), style: KappText.caption.copyWith(color: c.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (!_products) ...[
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
                child: Semantics(
                  button: true,
                  label: context.t('shop.addToCart', {'product': product.name}),
                  child: GestureDetector(
                    onTap: () => showDone(context, 'shop.added'),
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
