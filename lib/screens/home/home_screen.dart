import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../l10n/format.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../theme/colors.dart';
import '../../widgets/badges.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/park_card.dart';
import '../../widgets/screen.dart';

/// Figma "Home / Today": greeting, the nearest park, favourite parks and community tips.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final dog = app.myDog;
    final nearest = app.nearestPark;
    final active = app.activeVisit;
    final tips = app.places.where((p) => p.category != PlaceCategory.service && p.category != PlaceCategory.vet);
    return KappScreen(
      showBack: false,
      eyebrow: context.t('welcome.wordmark'),
      headerTrailing: PointsBadge(points: app.points, onTap: () => context.push(Routes.rewards)),
      title: context.t('home.greeting', {'dog': dog.name}),
      subtitle: context.format.weekdayDate(DateTime.now()),
      children: [
        Photo(dog.photo, height: 120, width: double.infinity, radius: 16, alignment: Photo.dogHead),
        if (active != null)
          ListRow(
            icon: KappIcons.pawPrint,
            iconColor: context.colors.accent,
            title: context.t('home.activeTitle'),
            subtitle: context.t('home.activeBody', {
              'dog': dog.name,
              'park': app.park(active.parkId).shortName,
              'time': context.format.time(active.end),
            }),
            onTap: () => context.push(Routes.activeVisit),
          )
        else
          NearestParkCard(
            park: nearest,
            onOpen: () => context.push(Routes.park(nearest.id)),
            onCheckIn: () => context.push(Routes.checkIn(nearest.id)),
          ),
        SectionHeading(context.t('home.favoritesToday')),
        for (final park in app.favoriteParks.take(2))
          ListRow(
            icon: KappIcons.trees,
            title: park.name,
            subtitle: favoriteParkStatus(context, park),
            onTap: () => context.push(Routes.park(park.id)),
          ),
        SectionHeading(context.t('home.communityTips')),
        for (final place in tips.take(3))
          ListRow(
            photo: place.photo,
            title: place.name,
            subtitle: placeSummary(context, place),
            onTap: () => context.push(Routes.place(place.id)),
          ),
        KappLink(label: context.t('home.seeAll'), onPressed: () => context.push(Routes.community)),
        SectionHeading(context.t('home.nearYou')),
        ParkCard(park: nearest, onTap: () => context.push(Routes.park(nearest.id))),
      ],
    );
  }
}

/// "Praegu pargis 6 koera · Õhtul 2 plaanitud külastust · Sõber: Peeter"
String favoriteParkStatus(BuildContext context, Park park) {
  final dogs = context.watch<AppState>().visitorsOf(park.id).length;
  return [
    dogs == 0
        ? context.t('home.quietNow')
        : context.t('home.dogsInPark', {'dogs': context.plural('common.dogs', dogs)}),
    park.plannedTonight == 0
        ? context.t('home.noPlansTonight')
        : context.plural('home.plannedTonight', park.plannedTonight),
    if (park.friendName != null) context.t('home.friend', {'name': park.friendName!}),
  ].join(' · ');
}

/// "Kohvik · 1,2 km · Mari soovitab" or "Rand · 3,1 km · 12 meeldimist"
String placeSummary(BuildContext context, Place place) {
  return [
    context.t('categories.${place.category.name}'),
    context.format.km(place.distanceKm),
    if (place.recommendedBy != null)
      context.t('home.recommendedBy', {'name': place.recommendedBy!})
    else
      context.plural('home.likes', place.likes),
  ].join(' · ');
}
