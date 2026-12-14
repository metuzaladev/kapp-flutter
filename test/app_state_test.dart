import 'package:flutter_test/flutter_test.dart';
import 'package:kapp/data/app_state.dart';
import 'package:kapp/data/models.dart';

void main() {
  late AppState app;

  setUp(() => app = AppState(now: DateTime(2026, 9, 30, 12)));

  test('starts signed out with sample data', () {
    expect(app.isSignedIn, isFalse);
    expect(app.myDog.name, 'Freddy');
    expect(app.points, 320);
    expect(app.nearestPark.id, 'politseiaia');
  });

  test('a new account must accept the terms first', () {
    app.signUp(name: 'Mari', email: 'mari@näide.ee');
    expect(app.isSignedIn, isTrue);
    expect(app.acceptedTerms, isFalse);
    expect(app.profile.name, 'Mari');
    app.acceptTerms();
    expect(app.acceptedTerms, isTrue);
  });

  test('favourites can be toggled', () {
    expect(app.isFavorite('hiiu'), isFalse);
    app.toggleFavorite('hiiu');
    expect(app.isFavorite('hiiu'), isTrue);
    app.toggleFavorite('hiiu');
    expect(app.isFavorite('hiiu'), isFalse);
  });

  test('checking in shows the dog in the park and earns paws', () {
    final before = app.visitorsOf('politseiaia').length;
    app.checkIn('politseiaia', app.myDog.id);
    expect(app.activeVisit, isNotNull);
    expect(app.visitorsOf('politseiaia').length, before + 1);
    expect(app.visitorsOf('politseiaia').first.id, app.myDog.id);
    expect(app.points, 325);

    app.endVisit();
    expect(app.activeVisit, isNull);
    expect(app.visitorsOf('politseiaia').length, before);
  });

  test('checking in replaces the plan for the same park', () {
    expect(app.nextPlannedVisit?.parkId, 'politseiaia');
    app.checkIn('politseiaia', app.myDog.id);
    expect(app.nextPlannedVisit, isNull);
  });

  test('a review is added to the park', () {
    app.rateVisit(parkId: 'karjamaa', rating: VisitRating.good, text: 'Tore rand!');
    expect(app.reviewsFor('karjamaa').first.text, 'Tore rand!');
    expect(app.reviewsFor('karjamaa').first.score, 4);
  });

  test('booking a service adds an upcoming booking and paws', () {
    final service = app.service('kapakoda');
    final booking = app.book(serviceId: service.id, offer: service.offers.last, time: DateTime(2100, 1, 1, 10));
    expect(app.upcomingBookings, contains(booking));
    expect(app.points, 340);
  });

  test('checking in is added to the paw history', () {
    app.checkIn('politseiaia', app.myDog.id);
    expect(app.pawHistory.first.reason, PawReason.checkIn);
    expect(app.pawHistory.first.amount, 5);
    expect(app.pawHistory.fold(0, (sum, e) => sum + e.amount), app.points);
  });

  test('paws can be exchanged in a partner shop for a coupon', () {
    final coupons = app.redemptions.length;
    final coupon = app.redeem('kapa-pagarikoda', 'kook');
    expect(coupon, isNotNull);
    expect(coupon!.code, startsWith('KAPP-'));
    expect(app.points, 320 - 140);
    expect(app.redemptions.length, coupons + 1);
    expect(app.pawHistory.first.amount, -140);
  });

  test('a shop item needs enough paws', () {
    app.redeem('rihm-ja-rakmed', 'rakmed'); // 220 → 100 left
    expect(app.redeem('rihm-ja-rakmed', 'rakmed'), isNull);
    expect(app.points, 100);
  });

  test('messages are added to the conversation', () {
    app.sendMessage('karl', 'Tulen ka!');
    expect(app.conversationWith('karl').last.text, 'Tulen ka!');
    expect(app.conversationWith('karl').last.fromMe, isTrue);
  });

  test('a blocked person disappears from friends and messages', () {
    app.block('liis');
    expect(app.friends.map((p) => p.id), isNot(contains('liis')));
    expect(app.conversations.map((c) => c.personId), isNot(contains('liis')));
  });

  test('filters count what is switched on and limit the distance', () {
    expect(app.activeFilterCount, 5);
    app.clearFilters();
    expect(app.activeFilterCount, 0);
    app.setFilters(distanceKm: 1);
    expect(app.filteredParks, isEmpty);
    app.setFilters(distanceKm: 5);
    expect(app.filteredParks.map((p) => p.id), ['politseiaia', 'tiigiveski', 'karjamaa']);
  });

  test('saving a dog adds a new one or updates an existing one', () {
    final freddy = app.myDog;
    app.saveDog(freddy.copyWith(weightKg: 13));
    expect(app.myDog.weightKg, 13);
    app.saveDog(
      Dog(
        id: 'new',
        name: 'Muki',
        breed: 'pug',
        sex: Sex.female,
        birthDate: DateTime(2025, 1, 1),
        photo: freddy.photo,
        size: DogSize.small,
      ),
    );
    expect(app.myDogs.map((d) => d.name), ['Freddy', 'Muki']);
  });

  test('friend requests can be sent, cancelled, accepted and declined', () {
    expect(app.friendshipWith('mari'), Friendship.friends);
    expect(app.friendshipWith('anu'), Friendship.none);
    expect(app.otherPeople.map((p) => p.id), containsAll(['anu', 'jaan']));

    app.sendFriendRequest('anu');
    expect(app.friendshipWith('anu'), Friendship.requestSent);
    app.cancelFriendRequest('anu');
    expect(app.friendshipWith('anu'), Friendship.none);

    expect(app.friendRequests.map((p) => p.id), ['eva']);
    app.acceptFriendRequest('eva');
    expect(app.friendshipWith('eva'), Friendship.friends);
    expect(app.friends.last.id, 'eva');
    expect(app.person('eva').friendSince, isNotNull);
    expect(app.friendRequests, isEmpty);
  });

  test('a declined friend request is gone', () {
    app.declineFriendRequest('eva');
    expect(app.friendshipWith('eva'), Friendship.none);
    expect(app.friendRequests, isEmpty);
  });

  test('a service the user adds can be removed again, partner services cannot', () {
    final count = app.services.length;
    final own = app.addService(name: 'Koerahotell Lumi', kind: ServiceKind.other, district: 'Pirita');
    expect(app.services.last.id, own.id);
    expect(own.addedByUser, isTrue);
    expect(own.offers, isEmpty);

    app.removeService(own.id);
    app.removeService('kapakoda');
    expect(app.services.length, count);
  });

  test('a report is stored when it is sent', () {
    app.sendReport(kind: 'parkIssue', about: 'politseiaia', text: '  Broken gate  ');
    expect(app.sentReports.single.kind, 'parkIssue');
    expect(app.sentReports.single.text, 'Broken gate');
  });
}
