import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../l10n/format.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Figma "Dog / Health": a private diary of vaccinations and vet visits.
class DogHealthScreen extends StatelessWidget {
  const DogHealthScreen({super.key, required this.dogId});

  final String dogId;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final dog = app.dog(dogId);
    final f = context.format;
    return KappScreen(
      title: context.t('health.title', {'dog': dog.name}),
      subtitle: context.t('health.subtitle'),
      children: [
        InfoCard(title: context.t('health.infoTitle'), body: context.t('health.infoBody')),
        SectionHeading(context.t('health.vaccinations')),
        for (final v in app.vaccinations)
          ListRow(
            icon: KappIcons.syringe,
            title: v.name,
            subtitle: [f.date(v.date), if (v.hasDocument) context.t('health.documentAdded')].join(' · '),
          ),
        KappButton(
          label: context.t('health.addVaccination'),
          style: ButtonStyleKind.secondary,
          onPressed: () => context.push(Routes.addVaccination(dog.id)),
        ),
        SectionHeading(context.t('health.vetVisits')),
        for (final visit in app.vetVisits)
          ListRow(
            icon: KappIcons.stethoscope,
            title: visit.title,
            subtitle: [
              f.date(visit.date),
              if (visit.weightKg != null) context.t('health.weight', {'kg': visit.weightKg!.round()}),
              if (visit.clinic.isNotEmpty) visit.clinic,
            ].join(' · '),
          ),
        KappButton(
          label: context.t('health.addVetVisit'),
          style: ButtonStyleKind.secondary,
          onPressed: () => context.push(Routes.addVetVisit(dog.id)),
        ),
      ],
    );
  }
}
