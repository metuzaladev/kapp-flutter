import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/demo_data.dart';
import '../../data/models.dart';
import '../../l10n/format.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../widgets/cards.dart';
import '../../widgets/chips.dart';
import '../../widgets/inputs.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Icon of a service kind.
String serviceIcon(ServiceKind kind) => switch (kind) {
  ServiceKind.grooming => KappIcons.scissors,
  ServiceKind.training => KappIcons.footprints,
  ServiceKind.clinic => KappIcons.stethoscope,
  ServiceKind.other => KappIcons.store,
};

/// Figma "Services / Discover": grooming, training and clinics.
///
/// Below the list the user can add a service that is missing, see AddServiceScreen.
class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  /// null shows every kind; tapping the selected chip again clears it.
  ServiceKind? _kind;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final services = app.services.where((s) => _kind == null || s.kind == _kind);
    return KappScreen(
      title: context.t('services.title'),
      subtitle: context.t('services.subtitle'),
      children: [
        ChipRow(
          padding: 0,
          children: [
            for (final kind in ServiceKind.values)
              KappChip(
                label: context.t('services.filter.${kind.name}'),
                icon: serviceIcon(kind),
                selected: _kind == kind,
                onTap: () => setState(() => _kind = _kind == kind ? null : kind),
              ),
          ],
        ),
        const Photo(Photos.groomer, height: 150, width: double.infinity, radius: 16),
        for (final service in services)
          ListRow(
            icon: serviceIcon(service.kind),
            title: '${service.name} · ${context.t('services.kind.${service.kind.name}').toLowerCase()}',
            subtitle: service.addedByUser
                ? '${service.district} · ${context.t('services.addedByYou')}'
                : context.t('services.summary', {
                    'district': service.district,
                    'price': context.format.price(service.priceFrom),
                  }),
            onTap: () => context.push(Routes.service(service.id)),
          ),
        AddBox(
          icon: KappIcons.store,
          title: context.t('services.addOwn'),
          subtitle: context.t('services.addOwnHint'),
          onTap: () => context.push(Routes.addService),
        ),
        InfoCard(title: context.t('services.futureTitle'), body: context.t('services.futureBody')),
      ],
    );
  }
}
