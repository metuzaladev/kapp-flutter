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
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/screen.dart';

/// Figma "Park / Reviews": the average rating and what others wrote.
class ParkReviewsScreen extends StatelessWidget {
  const ParkReviewsScreen({super.key, required this.parkId});

  final String parkId;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = context.watch<AppState>();
    final park = app.park(parkId);
    return KappScreen(
      title: context.t('reviews.title'),
      subtitle: park.name,
      children: [
        Container(
          padding: const EdgeInsets.all(KappSpace.s20),
          decoration: BoxDecoration(color: c.soft, borderRadius: KappRadius.card),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${context.format.rating(park.rating)} / 5', style: KappText.heading),
              const SizedBox(height: 4),
              Text(context.plural('reviews.basedOn', park.reviewCount), style: KappText.body.copyWith(color: c.muted)),
            ],
          ),
        ),
        for (final review in app.reviewsFor(park.id)) _ReviewRow(review: review),
        KappButton(label: context.t('reviews.add'), onPressed: () => context.push(Routes.addReview(park.id))),
      ],
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final dog = context.watch<AppState>().dogByName(review.dogName);
    return ListRow(
      photo: dog?.photo,
      title:
          '${context.t('common.ownerAndDog', {'owner': review.ownerName, 'dog': review.dogName})} · ${review.score}/5',
      subtitle: review.text,
    );
  }
}
