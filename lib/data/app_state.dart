import 'package:flutter/material.dart';

import 'demo_data.dart';
import 'models.dart';

/// The whole state of the app, kept in memory.
///
/// Screens read data from here and call its methods when the user does something
/// (for example [toggleFavorite] or [checkIn]). Every method ends with
/// [notifyListeners], so all screens that show the changed data rebuild themselves.
///
/// Screens get the state with `context.watch<AppState>()` (provided in app.dart).
class AppState extends ChangeNotifier {
  AppState({DateTime? now}) : this._fromDemo(DemoData(now ?? DateTime.now()));

  AppState._fromDemo(DemoData demo)
    : profile = demo.profile,
      _dogs = demo.dogs,
      people = demo.people,
      friendIds = demo.friendIds,
      receivedRequestIds = demo.friendRequestIds.toList(),
      parks = demo.parks,
      places = demo.places,
      services = demo.services.toList(),
      products = demo.products,
      feed = demo.feed,
      reviews = Map.of(demo.reviews),
      _favoriteParkIds = demo.favoriteParkIds,
      _visits = demo.visits,
      _conversations = demo.conversations,
      notifications = demo.notifications,
      _bookings = demo.bookings,
      _vaccinations = demo.vaccinations,
      _vetVisits = demo.vetVisits,
      _dogPhotos = demo.dogPhotos,
      shops = demo.shops,
      challenges = demo.challenges,
      _pawHistory = demo.pawHistory,
      _redemptions = demo.redemptions,
      points = demo.pawHistory.fold(0, (sum, e) => sum + e.amount);

  // ---------------------------------------------------------------------------
  // Account and app settings
  // ---------------------------------------------------------------------------

  bool isSignedIn = false;
  bool acceptedTerms = false;
  bool locationAllowed = false;
  Profile profile;

  /// null follows the phone's language (Settings → Keel → "Automaatne").
  Locale? locale;
  ThemeMode themeMode = ThemeMode.system;

  void signIn() {
    isSignedIn = true;
    acceptedTerms = true;
    notifyListeners();
  }

  /// A new account still has to accept the terms (Legal / Consent).
  void signUp({required String name, required String email}) {
    profile = profile.copyWith(name: name.isEmpty ? profile.name : name, email: email.isEmpty ? profile.email : email);
    isSignedIn = true;
    acceptedTerms = false;
    notifyListeners();
  }

  void acceptTerms() {
    acceptedTerms = true;
    notifyListeners();
  }

  void allowLocation(bool allowed) {
    locationAllowed = allowed;
    useMyLocation = allowed;
    notifyListeners();
  }

  void signOut() {
    isSignedIn = false;
    notifyListeners();
  }

  /// Deleting the account starts the app over with fresh sample data.
  void deleteAccount() {
    isSignedIn = false;
    acceptedTerms = false;
    notifyListeners();
  }

  void setLocale(Locale? value) {
    locale = value;
    notifyListeners();
  }

  void setThemeMode(ThemeMode value) {
    themeMode = value;
    notifyListeners();
  }

  void updateProfile(Profile value) {
    profile = value;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Dogs and health
  // ---------------------------------------------------------------------------

  List<Dog> _dogs;
  List<Vaccination> _vaccinations;
  List<VetVisit> _vetVisits;
  List<String> _dogPhotos;

  /// The user's own dogs.
  List<Dog> get myDogs => _dogs.where((d) => d.ownerId == null).toList();
  Dog get myDog => myDogs.first;
  Dog dog(String id) => _dogs.firstWhere((d) => d.id == id);
  Dog? dogByName(String name) => _dogs.where((d) => d.name == name).firstOrNull;

  List<Vaccination> get vaccinations => _vaccinations;
  List<VetVisit> get vetVisits => _vetVisits;
  List<String> get dogPhotos => _dogPhotos;

  void saveDog(Dog dog) {
    final exists = _dogs.any((d) => d.id == dog.id);
    _dogs = exists ? [for (final d in _dogs) d.id == dog.id ? dog : d] : [..._dogs, dog];
    notifyListeners();
  }

  void addVaccination(Vaccination v) {
    _vaccinations = [..._vaccinations, v];
    notifyListeners();
  }

  void addVetVisit(VetVisit v) {
    _vetVisits = [..._vetVisits, v];
    notifyListeners();
  }

  void addDogPhoto(String photo) {
    _dogPhotos = [photo, ..._dogPhotos];
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Parks, places and visits
  // ---------------------------------------------------------------------------

  final List<Park> parks;
  final List<Place> places;
  final Map<String, List<Review>> reviews;
  Set<String> _favoriteParkIds;
  List<Visit> _visits;

  Park park(String id) => parks.firstWhere((p) => p.id == id);
  Place place(String id) => places.firstWhere((p) => p.id == id);
  Park get nearestPark => parks.reduce((a, b) => a.distanceKm <= b.distanceKm ? a : b);

  bool isFavorite(String parkId) => _favoriteParkIds.contains(parkId);
  List<Park> get favoriteParks => parks.where((p) => isFavorite(p.id)).toList();

  void toggleFavorite(String parkId) {
    if (!_favoriteParkIds.remove(parkId)) _favoriteParkIds.add(parkId);
    notifyListeners();
  }

  List<Review> reviewsFor(String parkId) => reviews[parkId] ?? const [];

  /// Dogs present in the park right now, including the user's dog after checking in.
  List<Dog> visitorsOf(String parkId) {
    final ids = [if (activeVisit?.parkId == parkId) activeVisit!.dogId, ...park(parkId).visitorDogIds];
    return ids.map(dog).toList();
  }

  List<Visit> get visits => [..._visits]..sort((a, b) => b.start.compareTo(a.start));
  Visit? get activeVisit => _visits.where((v) => v.status == VisitStatus.active).firstOrNull;
  Visit? get nextPlannedVisit {
    final planned = _visits.where((v) => v.status == VisitStatus.planned).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    return planned.firstOrNull;
  }

  /// Marks the user's dog present for 60 minutes (Visit / Check In).
  void checkIn(String parkId, String dogId) {
    final now = DateTime.now();
    _visits = [
      for (final v in _visits)
        if (!(v.parkId == parkId && v.status == VisitStatus.planned)) v,
      Visit(
        id: 'v${now.millisecondsSinceEpoch}',
        parkId: parkId,
        dogId: dogId,
        start: now,
        end: now.add(const Duration(minutes: 60)),
        status: VisitStatus.active,
      ),
    ];
    _earn(PawReason.checkIn, 5, park(parkId).name);
    notifyListeners();
  }

  void endVisit() {
    final active = activeVisit;
    if (active == null) return;
    _visits = [for (final v in _visits) v == active ? v.copyWith(status: VisitStatus.done, end: DateTime.now()) : v];
    notifyListeners();
  }

  void planVisit({required String parkId, required String dogId, required DateTime start, required String message}) {
    _visits = [
      ..._visits,
      Visit(
        id: 'v${DateTime.now().millisecondsSinceEpoch}',
        parkId: parkId,
        dogId: dogId,
        start: start,
        end: start.add(const Duration(hours: 1)),
        status: VisitStatus.planned,
        message: message,
      ),
    ];
    notifyListeners();
  }

  /// Saves how the last visit to [parkId] went and adds the text as a review.
  void rateVisit({required String parkId, required VisitRating rating, required String text}) {
    final last = visits.where((v) => v.parkId == parkId && v.status == VisitStatus.done).firstOrNull;
    if (last != null) {
      _visits = [for (final v in _visits) v == last ? v.copyWith(rating: rating) : v];
    }
    if (text.trim().isNotEmpty) {
      final score = switch (rating) {
        VisitRating.veryGood => 5,
        VisitRating.good => 4,
        VisitRating.poor => 2,
      };
      reviews[parkId] = [
        Review(ownerName: profile.name, dogName: myDog.name, score: score, text: text.trim()),
        ...reviewsFor(parkId),
      ];
    }
    _earn(PawReason.review, 5, park(parkId).name);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Park filters (Explore / Filters)
  // ---------------------------------------------------------------------------

  Set<DogSize> filterSizes = {DogSize.medium};
  bool filterSmallDogArea = true;
  bool filterSwimming = true;
  bool filterLit = true;
  int filterDistanceKm = 5;

  /// How many filters are switched on (the badge on the filter button).
  int get activeFilterCount =>
      (filterSizes.isEmpty ? 0 : 1) +
      [filterSmallDogArea, filterSwimming, filterLit].where((on) => on).length +
      (filterDistanceKm < 10 ? 1 : 0);

  void setFilters({Set<DogSize>? sizes, bool? smallDogArea, bool? swimming, bool? lit, int? distanceKm}) {
    filterSizes = sizes ?? filterSizes;
    filterSmallDogArea = smallDogArea ?? filterSmallDogArea;
    filterSwimming = swimming ?? filterSwimming;
    filterLit = lit ?? filterLit;
    filterDistanceKm = distanceKm ?? filterDistanceKm;
    notifyListeners();
  }

  void clearFilters() {
    filterSizes = {};
    filterSmallDogArea = false;
    filterSwimming = false;
    filterLit = false;
    filterDistanceKm = 10;
    notifyListeners();
  }

  /// Parks that match the filters, nearest first.
  List<Park> get filteredParks {
    return parks.where((p) {
      if (p.distanceKm > filterDistanceKm) return false;
      if (filterSmallDogArea && !p.smallDogArea && !p.fenced) return false;
      return true;
    }).toList()..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
  }

  // ---------------------------------------------------------------------------
  // Friends, messages and notifications
  // ---------------------------------------------------------------------------

  final List<Person> people;
  List<String> friendIds;

  /// People the user has sent a friend request to. Without a server nobody answers, so
  /// the request stays open until the user cancels it.
  final Set<String> sentRequestIds = {};

  /// People who have sent the user a friend request.
  final List<String> receivedRequestIds;
  final Set<String> blockedIds = {};
  List<Conversation> _conversations;
  final List<AppNotification> notifications;

  Person person(String id) => people.firstWhere((p) => p.id == id);
  List<Person> get friends => friendIds.where((id) => !blockedIds.contains(id)).map(person).toList();

  /// People who are waiting for the user to accept their friend request.
  List<Person> get friendRequests => receivedRequestIds.where((id) => !blockedIds.contains(id)).map(person).toList();

  /// Dog owners from the parks the user is not friends with yet ("Leia uusi sõpru").
  List<Person> get otherPeople => people.where((p) {
    final friendship = friendshipWith(p.id);
    final notFriends = friendship == Friendship.none || friendship == Friendship.requestSent;
    return notFriends && !blockedIds.contains(p.id);
  }).toList();

  Friendship friendshipWith(String personId) {
    if (friendIds.contains(personId)) return Friendship.friends;
    if (sentRequestIds.contains(personId)) return Friendship.requestSent;
    if (receivedRequestIds.contains(personId)) return Friendship.requestReceived;
    return Friendship.none;
  }

  void sendFriendRequest(String personId) {
    sentRequestIds.add(personId);
    notifyListeners();
  }

  void cancelFriendRequest(String personId) {
    sentRequestIds.remove(personId);
    notifyListeners();
  }

  /// Accepting a request makes the two of you friends from today.
  void acceptFriendRequest(String personId) {
    receivedRequestIds.remove(personId);
    friendIds = [...friendIds, personId];
    final index = people.indexWhere((p) => p.id == personId);
    people[index] = people[index].befriendedOn(DateTime.now());
    notifyListeners();
  }

  void declineFriendRequest(String personId) {
    receivedRequestIds.remove(personId);
    notifyListeners();
  }

  List<Conversation> get conversations =>
      _conversations.where((c) => !blockedIds.contains(c.personId)).toList()
        ..sort((a, b) => b.last.time.compareTo(a.last.time));

  Conversation conversationWith(String personId) => _conversations.firstWhere(
    (c) => c.personId == personId,
    orElse: () => Conversation(personId: personId, messages: const []),
  );

  void sendMessage(String personId, String text) {
    final message = Message(fromMe: true, text: text, time: DateTime.now());
    final exists = _conversations.any((c) => c.personId == personId);
    _conversations = exists
        ? [for (final c in _conversations) c.personId == personId ? c.withMessage(message) : c]
        : [
            ..._conversations,
            Conversation(personId: personId, messages: [message]),
          ];
    notifyListeners();
  }

  void block(String personId) {
    blockedIds.add(personId);
    notifyListeners();
  }

  /// Everything the user has sent to the Käpp team: problem reports about a park, reports
  /// about a person, suggested places and new parks. Kept here so that sending really stores
  /// something; with Firebase these become documents in Firestore.
  final List<SentReport> sentReports = [];

  void sendReport({required String kind, required String about, required String text}) {
    sentReports.add(SentReport(kind: kind, about: about, text: text.trim(), sentAt: DateTime.now()));
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Services, bookings, Käpad and the shop
  // ---------------------------------------------------------------------------

  final List<Service> services;
  final List<Product> products;
  final List<FeedPost> feed;
  List<Booking> _bookings;

  /// Käpad (paws) earned by walks, visits and recommendations, minus what was spent in
  /// the shops. Starts as the sum of the sample history (320).
  int points;

  /// Everything earned and spent, newest first (Käpad → Ajalugu).
  List<PawEntry> _pawHistory;
  List<PawEntry> get pawHistory => [..._pawHistory]..sort((a, b) => b.time.compareTo(a.time));

  /// This week's challenges (Kuidas teenida).
  final List<PawChallenge> challenges;

  /// Shops that accept Käpad and the coupons the user got there.
  final List<PartnerShop> shops;
  List<Redemption> _redemptions;
  List<Redemption> get redemptions => [..._redemptions]..sort((a, b) => b.time.compareTo(a.time));

  PartnerShop shop(String id) => shops.firstWhere((s) => s.id == id);
  ShopItem shopItem(String shopId, String itemId) => shop(shopId).items.firstWhere((i) => i.id == itemId);
  Redemption redemption(String id) => _redemptions.firstWhere((r) => r.id == id);

  void _earn(PawReason reason, int amount, String detail) {
    points += amount;
    _pawHistory = [PawEntry(reason: reason, amount: amount, time: DateTime.now(), detail: detail), ..._pawHistory];
  }

  /// Exchanges paws for [itemId] in [shopId]. Returns the coupon, or null when the user
  /// does not have enough paws.
  Redemption? redeem(String shopId, String itemId) {
    final shop = this.shop(shopId);
    final item = shopItem(shopId, itemId);
    if (points < item.pawPrice) return null;
    final now = DateTime.now();
    final redemption = Redemption(
      id: 'r${now.microsecondsSinceEpoch}',
      shopId: shopId,
      itemId: itemId,
      code: couponCode(now.microsecondsSinceEpoch),
      time: now,
    );
    _redemptions = [..._redemptions, redemption];
    _earn(PawReason.redeem, -item.pawPrice, '${shop.name} · ${item.name}');
    notifyListeners();
    return redemption;
  }

  /// A short code like "KAPP-7Q4M" without letters that look alike (0/O, 1/I).
  static String couponCode(int seed) {
    const letters = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    var n = seed;
    final buffer = StringBuffer('KAPP-');
    for (var i = 0; i < 4; i++) {
      buffer.write(letters[n % letters.length]);
      n = n ~/ letters.length + 7919 * (i + 1);
    }
    return buffer.toString();
  }

  /// Days in a row the user has been outside.
  int streakDays = 5;

  Service service(String id) => services.firstWhere((s) => s.id == id);

  /// Adds a service that was missing from the list. It goes to the end of the list, right
  /// above the add button, and gets a sample photo of its kind (the app has no camera).
  Service addService({
    required String name,
    required ServiceKind kind,
    required String district,
    String description = '',
  }) {
    final service = Service(
      id: 'own-${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      kind: kind,
      district: district,
      location: userLocation,
      photo: switch (kind) {
        ServiceKind.grooming => Photos.groomer,
        ServiceKind.training => Photos.dogsRunning,
        ServiceKind.clinic => Photos.puppy,
        ServiceKind.other => Photos.cafeSign,
      },
      headline: '',
      description: description,
      offers: const [],
      distanceKm: 0,
      rating: 0,
      reviewCount: 0,
      addedByUser: true,
    );
    services.add(service);
    notifyListeners();
    return service;
  }

  void removeService(String id) {
    services.removeWhere((s) => s.id == id && s.addedByUser);
    notifyListeners();
  }

  List<Booking> get upcomingBookings {
    final now = DateTime.now();
    return _bookings.where((b) => !b.isPast(now)).toList()..sort((a, b) => a.time.compareTo(b.time));
  }

  List<Booking> get pastBookings {
    final now = DateTime.now();
    return _bookings.where((b) => b.isPast(now)).toList()..sort((a, b) => b.time.compareTo(a.time));
  }

  Booking book({required String serviceId, required ServiceOffer offer, required DateTime time, String note = ''}) {
    final booking = Booking(
      id: 'b${DateTime.now().millisecondsSinceEpoch}',
      serviceId: serviceId,
      offer: offer,
      dogId: myDog.id,
      time: time,
      note: note,
    );
    _bookings = [..._bookings, booking];
    _earn(PawReason.booking, 20, service(serviceId).name);
    notifyListeners();
    return booking;
  }

  // ---------------------------------------------------------------------------
  // Privacy, notification and location preferences
  // ---------------------------------------------------------------------------

  bool profileVisibleToFriends = true;
  bool allowFriendRequests = true;

  /// Notification switches by key (keys match `notificationSettings.*` in the translations).
  final Map<String, bool> notificationPrefs = {
    'messages': true,
    'friendsGoing': true,
    'parkAlerts': true,
    'visitReminders': false,
    'bookingUpdates': true,
    'healthReminders': true,
  };

  bool useMyLocation = false;
  String preferredRegion = 'Tallinn';
  int searchRadiusKm = 5;

  void setPrivacy({bool? profileVisible, bool? friendRequests}) {
    profileVisibleToFriends = profileVisible ?? profileVisibleToFriends;
    allowFriendRequests = friendRequests ?? allowFriendRequests;
    notifyListeners();
  }

  void setNotificationPref(String key, bool value) {
    notificationPrefs[key] = value;
    notifyListeners();
  }

  void setLocationPrefs({required bool useLocation, required String region, required int radiusKm}) {
    useMyLocation = useLocation;
    preferredRegion = region;
    searchRadiusKm = radiusKm;
    notifyListeners();
  }
}
