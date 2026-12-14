import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../l10n/format.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../theme/colors.dart';
import '../../theme/text_styles.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';
import 'services_screen.dart';

/// Figma "Service / Groomer": one provider with its offers.
class ServiceScreen extends StatelessWidget {
  const ServiceScreen({super.key, required this.serviceId});

  final String serviceId;

  @override
  Widget build(BuildContext context) {
    final service = context.watch<AppState>().service(serviceId);
    return KappScreen(
      title: service.name,
      subtitle: '${context.t('services.kind.${service.kind.name}')} · ${service.district}',
      children: service.addedByUser ? _ownService(context, service) : _partnerService(context, service),
    );
  }

  /// A Käpp partner: its offers, each of them can be booked.
  List<Widget> _partnerService(BuildContext context, Service service) {
    return [
      Photo(service.photo, height: 170, width: double.infinity, radius: 16),
      InfoCard(title: service.headline, body: service.description),
      for (var i = 0; i < service.offers.length; i++)
        ListRow(
          icon: serviceIcon(service.kind),
          title: service.offers[i].name,
          subtitle: offerSummary(
            context,
            service.offers[i].minutes,
            service.offers[i].price,
            service.offers[i].priceIsFrom,
          ),
          onTap: () => context.push(Routes.book(service.id, offer: i)),
        ),
      KappButton(label: context.t('service.chooseTime'), onPressed: () => context.push(Routes.book(service.id))),
    ];
  }

  /// A service the user added: their notes and a remove button, no booking.
  List<Widget> _ownService(BuildContext context, Service service) {
    return [
      Photo(service.photo, height: 170, width: double.infinity, radius: 16),
      InfoCard(
        icon: KappIcons.userCheck,
        title: context.t('service.ownTitle'),
        body: service.description.isEmpty ? context.t('service.ownNoNotes') : service.description,
      ),
      Text(context.t('service.ownNote'), style: KappText.body.copyWith(color: context.colors.muted)),
      KappButton(
        label: context.t('service.remove'),
        style: ButtonStyleKind.secondary,
        icon: KappIcons.trash,
        onPressed: () {
          context.read<AppState>().removeService(service.id);
          showDone(context, 'service.removed');
          context.pop();
        },
      ),
    ];
  }
}

/// "60 min · alates 35 €" or "15 min · 12 €".
String offerSummary(BuildContext context, int minutes, double price, bool priceIsFrom) {
  final formatted = context.format.price(price);
  return '$minutes min · ${priceIsFrom ? context.t('service.from', {'price': formatted}) : formatted}';
}
