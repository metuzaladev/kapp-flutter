import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../l10n/describe.dart';
import '../../l10n/format.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/chips.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Which notifications to show.
enum NotificationFilter { all, friends, parks }

/// Figma "Notifications / Activity": the Teated tab.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  NotificationFilter _filter = NotificationFilter.all;

  bool _matches(AppNotification n) => switch (_filter) {
    NotificationFilter.all => true,
    NotificationFilter.friends => n.isAboutFriends || n.type == NotificationType.message,
    NotificationFilter.parks => n.parkId != null,
  };

  /// A declined friend request disappears from the list.
  bool _isOpen(AppState app, AppNotification n) =>
      n.type != NotificationType.friendRequest || app.friendshipWith(n.personId!) != Friendship.none;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return KappScreen(
      showBack: false,
      title: context.t('notifications.title'),
      subtitle: context.t('notifications.subtitle'),
      headerTrailing: KappRoundButton(
        icon: KappIcons.messageCircle,
        tooltip: context.t('inbox.title'),
        size: 44,
        onPressed: () => context.push(Routes.inbox),
      ),
      children: [
        ChipRow(
          padding: 0,
          children: [
            for (final filter in NotificationFilter.values)
              KappChip(
                label: context.t('notifications.filter.${filter.name}'),
                icon: switch (filter) {
                  NotificationFilter.all => KappIcons.layers,
                  NotificationFilter.friends => KappIcons.users,
                  NotificationFilter.parks => KappIcons.trees,
                },
                selected: _filter == filter,
                onTap: () => setState(() => _filter = filter),
              ),
          ],
        ),
        for (final n in app.notifications.where(_matches).where((n) => _isOpen(app, n)))
          _NotificationRow(notification: n),
      ],
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({required this.notification});

  final AppNotification notification;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final n = notification;
    final person = n.personId == null ? null : app.person(n.personId!);
    final park = n.parkId == null ? null : app.park(n.parkId!);
    return switch (n.type) {
      NotificationType.friendPlan => ListRow(
        icon: KappIcons.calendar,
        title: context.t('notifications.friendPlan', {'dog': app.dog(person!.dogId).name}),
        subtitle: '${park!.name} · ${context.format.timeRange(n.start!, n.end!)}',
        onTap: () => context.push(Routes.park(park.id)),
      ),
      // Once accepted, the request turns into "Eva ja Miki on nüüd sinu sõbrad".
      NotificationType.friendRequest when app.friendshipWith(person!.id) == Friendship.friends => ListRow(
        photo: person.avatar,
        title: context.t('notifications.newFriend'),
        subtitle: context.t('notifications.newFriendBody', {'who': personAndDog(context, person)}),
        onTap: () => context.push(Routes.friend(person.id)),
      ),
      NotificationType.friendRequest => ListRow(
        photo: person!.avatar,
        title: context.t('notifications.friendRequest'),
        subtitle: context.t('notifications.friendRequestBody', {'who': personAndDog(context, person)}),
        onTap: () => context.push(Routes.friend(person.id)),
        trailing: KappButton(
          label: context.t('friends.accept'),
          small: true,
          expand: false,
          onPressed: () => app.acceptFriendRequest(person.id),
        ),
      ),
      NotificationType.parkAlert => ListRow(
        icon: KappIcons.triangleAlert,
        title: context.t('notifications.parkAlert'),
        subtitle: context.t('notifications.parkAlertBody', {'park': park!.shortName}),
        onTap: () => context.push(Routes.park(park.id)),
      ),
      NotificationType.message => ListRow(
        photo: person!.avatar,
        title: context.t('notifications.message', {'name': person.name}),
        subtitle: n.text,
        onTap: () => context.push(Routes.conversation(person.id)),
      ),
    };
  }
}
