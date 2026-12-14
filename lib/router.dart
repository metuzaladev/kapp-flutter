import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'data/app_state.dart';
import 'screens/account/delete_account_screen.dart';
import 'screens/account/legal_screens.dart';
import 'screens/account/location_permission_screen.dart';
import 'screens/account/log_in_screen.dart';
import 'screens/account/onboarding_screens.dart';
import 'screens/account/reset_password_screen.dart';
import 'screens/account/sign_up_screen.dart';
import 'screens/account/welcome_screen.dart';
import 'screens/app_shell.dart';
import 'screens/community/conversation_screen.dart';
import 'screens/community/favorite_parks_screen.dart';
import 'screens/community/friend_profile_screen.dart';
import 'screens/community/friends_screen.dart';
import 'screens/community/inbox_screen.dart';
import 'screens/community/meetups_empty_screen.dart';
import 'screens/community/notifications_screen.dart';
import 'screens/community/report_user_screen.dart';
import 'screens/dogs/add_vaccination_screen.dart';
import 'screens/dogs/dog_health_screen.dart';
import 'screens/dogs/dog_photos_screen.dart';
import 'screens/dogs/dog_profile_screen.dart';
import 'screens/dogs/edit_dog_screen.dart';
import 'screens/dogs/my_dogs_screen.dart';
import 'screens/dogs/vet_visit_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/map/community_screen.dart';
import 'screens/map/map_screen.dart';
import 'screens/map/park_list_screen.dart';
import 'screens/map/park_reviews_screen.dart';
import 'screens/map/park_screen.dart';
import 'screens/map/park_visitors_screen.dart';
import 'screens/map/place_screen.dart';
import 'screens/map/suggest_place_screen.dart';
import 'screens/profile/demo_guide_screen.dart';
import 'screens/profile/edit_profile_screen.dart';
import 'screens/profile/help_screen.dart';
import 'screens/profile/location_settings_screen.dart';
import 'screens/profile/notification_settings_screen.dart';
import 'screens/profile/privacy_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/profile/settings_screen.dart';
import 'screens/rewards/coupon_screen.dart';
import 'screens/rewards/earn_screen.dart';
import 'screens/rewards/paw_history_screen.dart';
import 'screens/rewards/rewards_screen.dart';
import 'screens/rewards/shop_screen.dart';
import 'screens/rewards/store_screen.dart';
import 'screens/services/add_park_screen.dart';
import 'screens/services/add_service_screen.dart';
import 'screens/services/booking_confirmed_screen.dart';
import 'screens/services/booking_screen.dart';
import 'screens/services/my_bookings_screen.dart';
import 'screens/services/offline_screen.dart';
import 'screens/services/service_screen.dart';
import 'screens/services/services_screen.dart';
import 'screens/visits/active_visit_screen.dart';
import 'screens/visits/add_review_screen.dart';
import 'screens/visits/check_in_screen.dart';
import 'screens/visits/plan_visit_screen.dart';
import 'screens/visits/report_issue_screen.dart';
import 'screens/visits/visit_history_screen.dart';
import 'screens/visits/visit_planned_screen.dart';

/// All paths of the app in one place. Screens navigate with e.g. `context.push(Routes.park(id))`.
///
/// Paths under /home, /map, /notifications and /profile are shown inside the tab shell
/// (with the bottom navigation). The others open full screen on top of it, like in Figma.
abstract final class Routes {
  // Before signing in
  static const welcome = '/welcome';
  static const onboardingDiscover = '/onboarding/discover';
  static const onboardingConnect = '/onboarding/connect';
  static const signUp = '/sign-up';
  static const logIn = '/log-in';
  static const resetPassword = '/reset-password';
  static const consent = '/legal/consent';
  static String legal(String document) => '/legal/$document';
  static const locationPermission = '/permissions/location';

  // Tabs
  static const home = '/home';
  static const map = '/map';
  static const notifications = '/notifications';
  static const profile = '/profile';

  // Home tab
  static const services = '/home/services';
  static String service(String id) => '/home/services/$id';
  static const offline = '/home/offline';

  // Map tab
  static const parkList = '/map/parks';
  static String park(String id) => '/map/park/$id';
  static String parkVisitors(String id) => '/map/park/$id/visitors';
  static String parkReviews(String id) => '/map/park/$id/reviews';
  static String place(String id) => '/map/place/$id';
  static const community = '/map/community';

  // Profile tab
  static const myDogs = '/profile/dogs';
  static String dog(String id) => '/profile/dogs/$id';
  static String dogHealth(String id) => '/profile/dogs/$id/health';
  static String dogPhotos(String id) => '/profile/dogs/$id/photos';
  static const visits = '/profile/visits';
  static const friends = '/profile/friends';
  static String friend(String id) => '/profile/friends/$id';
  static const inbox = '/profile/messages';
  static const favorites = '/profile/favorites';
  static const meetups = '/profile/meetups';
  static const bookings = '/profile/bookings';
  static const rewards = '/profile/rewards';
  static const earn = '/profile/rewards/earn';
  static const pawHistory = '/profile/rewards/history';
  static const shop = '/profile/shop';
  static String store(String id) => '/profile/shop/store/$id';
  static String coupon(String id) => '/profile/shop/coupon/$id';
  static const demoGuide = '/profile/demo';
  static const settings = '/profile/settings';
  static const privacy = '/profile/settings/privacy';
  static const notificationSettings = '/profile/settings/notifications';
  static const locationSettings = '/profile/settings/location';
  static const help = '/profile/help';

  // Full-screen flows
  static String checkIn(String parkId) => '/check-in/$parkId';
  static const activeVisit = '/visit/active';
  static String planVisit(String parkId) => '/plan/$parkId';
  static const visitPlanned = '/plan-done';
  static String addReview(String parkId) => '/review/$parkId';
  static String reportIssue(String parkId) => '/report/$parkId';
  static String editDog(String id) => '/dog-edit/$id';
  static const newDog = '/dog-edit/new';
  static String addVaccination(String dogId) => '/health/$dogId/vaccination';
  static String addVetVisit(String dogId) => '/health/$dogId/vet-visit';
  static String conversation(String personId) => '/messages/$personId';
  static String reportUser(String personId) => '/safety/$personId';
  static String book(String serviceId, {int offer = 0}) => '/book/$serviceId?offer=$offer';
  static String bookingConfirmed(String bookingId) => '/booking-confirmed/$bookingId';
  static const addPark = '/add-park';
  static const addService = '/add-service';
  static const suggestPlace = '/suggest-place';
  static const editProfile = '/profile-edit';
  static const deleteAccount = '/account/delete';
}

/// Builds the router. Signing in or out and accepting the terms move to the right screen.
GoRouter buildRouter(AppState app) {
  final rootKey = GlobalKey<NavigatorState>();

  // The router checks [redirect] again only when signing in or the terms change. If it
  // listened to every change of the app state, a form that saves and then goes back
  // (`context.pop()`) would be sent back to the form by that check.
  final access = ValueNotifier((app.isSignedIn, app.acceptedTerms));
  app.addListener(() => access.value = (app.isSignedIn, app.acceptedTerms));

  /// A full-screen route that opens above the tab bar.
  GoRoute full(String path, Widget Function(GoRouterState s) build) =>
      GoRoute(path: path, parentNavigatorKey: rootKey, builder: (context, s) => build(s));

  /// A route inside a tab (keeps the bottom navigation).
  GoRoute tab(String path, Widget Function(GoRouterState s) build, {List<RouteBase> routes = const []}) =>
      GoRoute(path: path, builder: (context, s) => build(s), routes: routes);

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: Routes.home,
    refreshListenable: access,
    redirect: (context, state) {
      final path = state.matchedLocation;
      const publicPrefixes = ['/welcome', '/onboarding', '/sign-up', '/log-in', '/reset-password'];
      final isPublic = publicPrefixes.any(path.startsWith);
      if (!app.isSignedIn) return isPublic ? null : Routes.welcome;
      if (!app.acceptedTerms) return path.startsWith('/legal') ? null : Routes.consent;
      if (isPublic) return Routes.home;
      return null;
    },
    routes: [
      // Before signing in
      full(Routes.welcome, (s) => const WelcomeScreen()),
      full(Routes.onboardingDiscover, (s) => const OnboardingDiscoverScreen()),
      full(Routes.onboardingConnect, (s) => const OnboardingConnectScreen()),
      full(Routes.signUp, (s) => const SignUpScreen()),
      full(Routes.logIn, (s) => const LogInScreen()),
      full(Routes.resetPassword, (s) => const ResetPasswordScreen()),
      full(Routes.consent, (s) => const ConsentScreen()),
      full('/legal/:document', (s) => LegalDocumentScreen(document: s.pathParameters['document']!)),
      full(Routes.locationPermission, (s) => const LocationPermissionScreen()),

      // The four tabs with everything that keeps the bottom navigation
      ShellRoute(
        builder: (context, state, child) => AppShell(location: state.uri.path, child: child),
        routes: [
          tab(
            Routes.home,
            (s) => const HomeScreen(),
            routes: [
              tab('services', (s) => const ServicesScreen()),
              tab('services/:id', (s) => ServiceScreen(serviceId: s.pathParameters['id']!)),
              tab('offline', (s) => const OfflineScreen()),
            ],
          ),
          tab(
            Routes.map,
            (s) => const MapScreen(),
            routes: [
              tab('parks', (s) => const ParkListScreen()),
              tab('park/:id', (s) => ParkScreen(parkId: s.pathParameters['id']!)),
              tab('park/:id/visitors', (s) => ParkVisitorsScreen(parkId: s.pathParameters['id']!)),
              tab('park/:id/reviews', (s) => ParkReviewsScreen(parkId: s.pathParameters['id']!)),
              tab('place/:id', (s) => PlaceScreen(placeId: s.pathParameters['id']!)),
              tab('community', (s) => const CommunityScreen()),
            ],
          ),
          tab(Routes.notifications, (s) => const NotificationsScreen()),
          tab(
            Routes.profile,
            (s) => const ProfileScreen(),
            routes: [
              tab('dogs', (s) => const MyDogsScreen()),
              tab('dogs/:id', (s) => DogProfileScreen(dogId: s.pathParameters['id']!)),
              tab('dogs/:id/health', (s) => DogHealthScreen(dogId: s.pathParameters['id']!)),
              tab('dogs/:id/photos', (s) => DogPhotosScreen(dogId: s.pathParameters['id']!)),
              tab('visits', (s) => const VisitHistoryScreen()),
              tab('friends', (s) => const FriendsScreen()),
              tab('friends/:id', (s) => FriendProfileScreen(personId: s.pathParameters['id']!)),
              tab('messages', (s) => const InboxScreen()),
              tab('favorites', (s) => const FavoriteParksScreen()),
              tab('meetups', (s) => const MeetupsEmptyScreen()),
              tab('bookings', (s) => const MyBookingsScreen()),
              tab('rewards', (s) => const RewardsScreen()),
              tab('rewards/earn', (s) => const EarnScreen()),
              tab('rewards/history', (s) => const PawHistoryScreen()),
              tab('shop', (s) => const ShopScreen()),
              tab('shop/store/:id', (s) => StoreScreen(shopId: s.pathParameters['id']!)),
              tab('shop/coupon/:id', (s) => CouponScreen(redemptionId: s.pathParameters['id']!)),
              tab('demo', (s) => const DemoGuideScreen()),
              tab('settings', (s) => const SettingsScreen()),
              tab('settings/privacy', (s) => const PrivacyScreen()),
              tab('settings/notifications', (s) => const NotificationSettingsScreen()),
              tab('settings/location', (s) => const LocationSettingsScreen()),
              tab('help', (s) => const HelpScreen()),
            ],
          ),
        ],
      ),

      // Full-screen flows
      full('/check-in/:parkId', (s) => CheckInScreen(parkId: s.pathParameters['parkId']!)),
      full(Routes.activeVisit, (s) => const ActiveVisitScreen()),
      full('/plan/:parkId', (s) => PlanVisitScreen(parkId: s.pathParameters['parkId']!)),
      full(Routes.visitPlanned, (s) => const VisitPlannedScreen()),
      full('/review/:parkId', (s) => AddReviewScreen(parkId: s.pathParameters['parkId']!)),
      full('/report/:parkId', (s) => ReportIssueScreen(parkId: s.pathParameters['parkId']!)),
      full('/dog-edit/:id', (s) => EditDogScreen(dogId: s.pathParameters['id']!)),
      full('/health/:dogId/vaccination', (s) => AddVaccinationScreen(dogId: s.pathParameters['dogId']!)),
      full('/health/:dogId/vet-visit', (s) => VetVisitScreen(dogId: s.pathParameters['dogId']!)),
      full('/messages/:personId', (s) => ConversationScreen(personId: s.pathParameters['personId']!)),
      full('/safety/:personId', (s) => ReportUserScreen(personId: s.pathParameters['personId']!)),
      full(
        '/book/:serviceId',
        (s) => BookingScreen(
          serviceId: s.pathParameters['serviceId']!,
          offerIndex: int.tryParse(s.uri.queryParameters['offer'] ?? '') ?? 0,
        ),
      ),
      full('/booking-confirmed/:id', (s) => BookingConfirmedScreen(bookingId: s.pathParameters['id']!)),
      full(Routes.addPark, (s) => const AddParkScreen()),
      full(Routes.addService, (s) => const AddServiceScreen()),
      full(Routes.suggestPlace, (s) => const SuggestPlaceScreen()),
      full(Routes.editProfile, (s) => const EditProfileScreen()),
      full(Routes.deleteAccount, (s) => const DeleteAccountScreen()),
    ],
  );
}
