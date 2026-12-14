import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kapp/app.dart';
import 'package:kapp/data/app_state.dart';
import 'package:kapp/data/connection.dart';
import 'package:kapp/data/models.dart';
import 'package:kapp/l10n/translations.dart';
import 'package:kapp/router.dart';
import 'package:kapp/widgets/map.dart';

/// Every screen of the Figma design, with sample ids.
List<String> allPaths(AppState app) {
  final service = app.service('kapakoda');
  final booking = app.book(serviceId: service.id, offer: service.offers.first, time: DateTime(2100, 1, 1, 13));
  final ownService = app.addService(name: 'Koerahotell Lumi', kind: ServiceKind.other, district: 'Pirita');
  return [
    Routes.home,
    Routes.services,
    Routes.service('kapakoda'),
    Routes.service(ownService.id), // a service the user added
    Routes.addService,
    Routes.offline,
    Routes.map,
    Routes.parkList,
    Routes.park('politseiaia'),
    Routes.parkVisitors('politseiaia'),
    Routes.parkReviews('politseiaia'),
    Routes.place('kapakoda'),
    Routes.place('kalamaja-kiri'),
    Routes.community,
    Routes.notifications,
    Routes.profile,
    Routes.myDogs,
    Routes.dog('freddy'),
    Routes.dogHealth('freddy'),
    Routes.dogPhotos('freddy'),
    Routes.visits,
    Routes.friends,
    Routes.friend('mari'),
    Routes.friend('anu'), // not a friend yet: "Saada sõbrakutse"
    Routes.friend('eva'), // has sent the user a friend request
    Routes.inbox,
    Routes.favorites,
    Routes.meetups,
    Routes.bookings,
    Routes.rewards,
    Routes.earn,
    Routes.pawHistory,
    Routes.shop,
    for (final shop in app.shops) Routes.store(shop.id),
    Routes.coupon(app.redemptions.first.id),
    Routes.demoGuide,
    Routes.settings,
    Routes.privacy,
    Routes.notificationSettings,
    Routes.locationSettings,
    Routes.help,
    Routes.checkIn('politseiaia'),
    Routes.planVisit('politseiaia'),
    Routes.visitPlanned,
    Routes.addReview('politseiaia'),
    Routes.reportIssue('politseiaia'),
    Routes.editDog('freddy'),
    Routes.newDog,
    Routes.addVaccination('freddy'),
    Routes.addVetVisit('freddy'),
    Routes.conversation('mari'),
    Routes.reportUser('mari'),
    Routes.book('kapakoda'),
    Routes.bookingConfirmed(booking.id),
    Routes.addPark,
    Routes.suggestPlace,
    Routes.editProfile,
    Routes.deleteAccount,
    Routes.legal('privacy'),
    Routes.legal('terms'),
    Routes.locationPermission,
    Routes.activeVisit,
  ];
}

/// The screens shown before signing in.
const signedOutPaths = [
  Routes.welcome,
  Routes.onboardingDiscover,
  Routes.onboardingConnect,
  Routes.signUp,
  Routes.logIn,
  Routes.resetPassword,
];

/// The phone sizes every screen is checked on (logical pixels). qa-lab rotates the phone and
/// uses small Android phones, so landscape and a small screen must not overflow either.
const phoneSizes = {
  'portrait': Size(390, 844), // the Figma frame size
  'landscape': Size(844, 390),
  'small phone': Size(320, 568),
};

Future<void> startApp(WidgetTester tester, AppState app, {Size size = const Size(390, 844)}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(KappApp(state: app));
  await tester.pumpAndSettle();
}

GoRouter routerOf(WidgetTester tester) => GoRouter.of(tester.element(find.byType(Scaffold).first));

Future<void> visitAll(WidgetTester tester, List<String> paths) async {
  // Errors (for example overflows) are collected so that one run lists every broken screen.
  final errors = <String>[];
  for (final path in paths) {
    routerOf(tester).go(path);
    await tester.pumpAndSettle();
    final error = tester.takeException();
    if (error != null) {
      final text = error is FlutterError ? error.toStringDeep() : '$error';
      errors.add('screen $path: ${text.split('\n').take(3).join(' ')}');
      continue;
    }
    // A key that was not found in the translations shows up as text with dots, e.g. "home.title".
    final rawKeys = find.byWidgetPredicate((w) => w is Text && RegExp(r'^[a-z]+\.[a-zA-Z.]+$').hasMatch(w.data ?? ''));
    expect(rawKeys, findsNothing, reason: 'untranslated text on $path');
  }
  if (errors.isNotEmpty) fail(errors.join('\n'));
}

/// Tests draw text with a placeholder font by default; the real fonts give real text widths,
/// so a text that overflows here also overflows on a phone.
Future<void> loadFonts() async {
  final fonts = {
    'Manrope': ['Manrope_700Bold', 'Manrope_800ExtraBold'],
    'DM Sans': ['DMSans_400Regular', 'DMSans_500Medium', 'DMSans_700Bold'],
  };
  for (final entry in fonts.entries) {
    final loader = FontLoader(entry.key);
    for (final file in entry.value) {
      loader.addFont(rootBundle.load('assets/fonts/$file.ttf'));
    }
    await loader.load();
  }
}

void main() {
  setUpAll(() async {
    await loadFonts();
    await Translations.preload();
  });

  setUp(() {
    KappMap.loadTiles = false;
    hasInternet = () async => true;
  });

  for (final language in ['et', 'en', 'ru']) {
    testWidgets('every screen opens without errors ($language)', (tester) async {
      final app = AppState()
        ..setLocale(Locale(language))
        ..signIn();
      await startApp(tester, app);
      await visitAll(tester, allPaths(app));
    });

    testWidgets('the screens before signing in open without errors ($language)', (tester) async {
      final app = AppState()..setLocale(Locale(language));
      await startApp(tester, app);
      await visitAll(tester, signedOutPaths);
    });
  }

  // Landscape and a small phone: every screen, in every language, without overflow.
  for (final entry in phoneSizes.entries.skip(1)) {
    for (final language in ['et', 'en', 'ru']) {
      testWidgets('every screen fits on ${entry.key} ($language)', (tester) async {
        final app = AppState()..setLocale(Locale(language));
        await startApp(tester, app, size: entry.value);
        await visitAll(tester, signedOutPaths);
        app.signIn();
        await visitAll(tester, allPaths(app));
      });
    }
  }

  // qa-lab measures tap targets on an Android phone: Android asks for at least 48 × 48 dp.
  // Flutter's androidTapTargetGuideline checks every tappable element on the screen.
  testWidgets('every tappable element is at least 48 × 48 dp', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = AppState()..setLocale(const Locale('et'));
    await startApp(tester, app);
    final problems = <String>[];
    Future<void> check(List<String> paths) async {
      for (final path in paths) {
        routerOf(tester).go(path);
        await tester.pumpAndSettle();
        final result = await androidTapTargetGuideline.evaluate(tester);
        if (!result.passed) problems.add('$path:\n${result.reason}');
      }
    }

    await check(signedOutPaths);
    app.signIn();
    await check(allPaths(app));
    semantics.dispose();
    if (problems.isNotEmpty) fail(problems.join('\n'));
  });

  // qa-lab finds the login fields by their autofill hints (labels in Estonian are not enough).
  testWidgets('the login fields are marked as e-mail and password', (tester) async {
    final app = AppState()..setLocale(const Locale('et'));
    await startApp(tester, app);
    routerOf(tester).go(Routes.logIn);
    await tester.pumpAndSettle();
    final fields = tester.widgetList<TextField>(find.byType(TextField)).toList();
    expect(fields[0].autofillHints, [AutofillHints.email]);
    expect(fields[1].autofillHints, [AutofillHints.password]);
    expect(fields[1].obscureText, isTrue);
  });

  testWidgets('dark mode renders every tab', (tester) async {
    final app = AppState()
      ..setThemeMode(ThemeMode.dark)
      ..signIn();
    await startApp(tester, app);
    await visitAll(tester, [Routes.home, Routes.map, Routes.notifications, Routes.profile, Routes.settings]);
  });

  testWidgets('logging in leads to the home screen', (tester) async {
    final app = AppState()..setLocale(const Locale('et'));
    await startApp(tester, app);
    expect(find.text('Koerad ühendavad inimesi.'), findsOneWidget);

    await tester.tap(find.text('Mul on juba konto'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'kristofer@näide.ee');
    await tester.enterText(find.byType(TextField).at(1), 'salasõna123');
    await tester.ensureVisible(find.text('Logi sisse').last);
    await tester.tap(find.text('Logi sisse').last);
    await tester.pumpAndSettle();

    expect(app.isSignedIn, isTrue);
    expect(find.text('Õue, Freddy?'), findsOneWidget);
  });

  testWidgets('checking in from the home screen shows the active visit', (tester) async {
    final app = AppState()
      ..setLocale(const Locale('et'))
      ..signIn();
    await startApp(tester, app);

    await tester.tap(find.text('Oleme siin').first);
    await tester.pumpAndSettle();
    expect(find.text('Oletegi kohal!'), findsOneWidget);

    await tester.tap(find.text('Märgi kohalolek'));
    await tester.pumpAndSettle();
    expect(find.text('Head mängimist!'), findsOneWidget);
    expect(app.activeVisit?.parkId, 'politseiaia');
  });

  testWidgets('a friend request can be sent from a dog owner\'s profile', (tester) async {
    final app = AppState()
      ..setLocale(const Locale('et'))
      ..signIn();
    await startApp(tester, app);
    routerOf(tester).go(Routes.friend('anu'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saada sõbrakutse'));
    await tester.pumpAndSettle();
    expect(find.text('Sõbrakutse saadetud'), findsOneWidget);
    expect(app.friendshipWith('anu'), Friendship.requestSent);

    await tester.tap(find.text('Tühista kutse'));
    await tester.pumpAndSettle();
    expect(find.text('Saada sõbrakutse'), findsOneWidget);
  });

  testWidgets('a friend request can be accepted in the notifications', (tester) async {
    final app = AppState()
      ..setLocale(const Locale('et'))
      ..signIn();
    await startApp(tester, app);
    routerOf(tester).go(Routes.notifications);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kinnita'));
    await tester.pumpAndSettle();
    expect(find.text('Uus sõber'), findsOneWidget);
    expect(app.friends.map((p) => p.id), contains('eva'));
  });

  testWidgets('a missing service can be added to the services list', (tester) async {
    final app = AppState()
      ..setLocale(const Locale('et'))
      ..signIn();
    await startApp(tester, app);
    routerOf(tester).go(Routes.services);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Lisa teenus, mida siin pole'));
    await tester.tap(find.text('Lisa teenus, mida siin pole'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Koerahotell Lumi');
    await tester.tap(find.text('Muu'));
    await tester.enterText(find.byType(TextField).at(1), 'Pirita');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lisa teenus').last);
    await tester.pumpAndSettle();

    expect(app.services.last.name, 'Koerahotell Lumi');
    expect(app.services.last.kind, ServiceKind.other);
    expect(find.text('Koerahotell Lumi · muu'), findsOneWidget);
  });

  testWidgets('full-screen screens can open tab screens', (tester) async {
    final app = AppState()
      ..setLocale(const Locale('et'))
      ..signIn();
    await startApp(tester, app);

    Future<void> openAndTap(String screen, String button) async {
      unawaited(routerOf(tester).push(screen));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(button));
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    await openAndTap(Routes.visitPlanned, 'Kutsu sõpru kaasa');
    expect(find.text('Oma kamp'), findsOneWidget);
    await openAndTap(Routes.conversation('mari'), 'Ühine mänguplaan');
    app.checkIn('politseiaia', 'freddy');
    await openAndTap(Routes.activeVisit, 'Vaata mängusõpru');
    expect(find.text('Praegu pargis'), findsOneWidget);
  });
}
