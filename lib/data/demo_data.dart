import 'package:latlong2/latlong.dart';

import '../widgets/kapp_icon.dart';
import 'models.dart';

/// Sample data the app starts with. There is no server: everything the user does changes
/// this data in memory (see AppState) and is gone after a restart.
///
/// Names, places and texts follow the Figma design. Dates are relative to "now", so the
/// app always shows a plan for today, a booking in two days and so on.

/// Photos exported from the Figma file.
abstract final class Photos {
  static const _dir = 'assets/images/photos';
  static const freddy = '$_dir/freddy.jpg';
  static const luna = '$_dir/dog-frenchie.jpg';
  static const rex = '$_dir/dog-beach.jpg';
  static const bella = '$_dir/dog-golden.jpg';
  static const charlie = '$_dir/dog-smile.jpg';
  static const max = '$_dir/dog-pug.jpg';
  static const kusti = '$_dir/dog-jack.jpg';
  static const pontu = '$_dir/dog-corgi.jpg';
  static const miki = '$_dir/dog-corgi-lying.jpg';
  static const puppy = '$_dir/dog-puppy.jpg';
  static const collie = '$_dir/dog-collie.jpg';
  static const dogsRunning = '$_dir/dogs-running.jpg';
  static const parkPolitseiaia = '$_dir/park-politseiaia.jpg';
  static const parkKarjamaa = '$_dir/park-karjamaa.jpg';
  static const cafe = '$_dir/place-cafe.jpg';
  static const cafeSign = '$_dir/place-cafe-sign.jpg';
  static const groomer = '$_dir/service-groomer.jpg';
  static const bones = '$_dir/product-bones.jpg';
  static const treats = '$_dir/product-treats.jpg';
}

/// Where the user is on the map (Tallinn city centre).
const userLocation = LatLng(59.4355, 24.7460);

/// The signed-in user's dog. Other dogs belong to people in the community.
const myDogId = 'freddy';

class DemoData {
  DemoData(this.now);

  final DateTime now;

  DateTime _today(int hour, [int minute = 0]) => DateTime(now.year, now.month, now.day, hour, minute);
  DateTime _daysAgo(int days, int hour, [int minute = 0]) => _today(hour, minute).subtract(Duration(days: days));
  DateTime _inDays(int days, int hour, [int minute = 0]) => _today(hour, minute).add(Duration(days: days));

  Profile get profile => const Profile(
    name: 'Kristofer',
    email: 'kristofer@näide.ee',
    region: 'Tallinn',
    bio: 'Freddy inimene. Alati valmis jalutama.',
    interests: {'walking', 'nature', 'dogs'},
  );

  List<Dog> get dogs => [
    Dog(
      id: myDogId,
      name: 'Freddy',
      breed: 'cardiganCorgi',
      sex: Sex.male,
      birthDate: DateTime(now.year, now.month - 5, now.day),
      photo: Photos.freddy,
      size: DogSize.small,
      weightKg: 12,
      traits: const [DogTrait.friendly, DogTrait.playful, DogTrait.shy],
      tagline: 'Väike koer, suur uudishimu.',
      bio: 'Armastab nuusutada ja omas tempos tutvuda. Kõige mõnusam on mängida rahulike koertega.',
    ),
    Dog(
      id: 'luna',
      name: 'Luna',
      breed: 'frenchBulldog',
      sex: Sex.female,
      birthDate: DateTime(now.year - 2, now.month, 1),
      photo: Photos.luna,
      size: DogSize.small,
      traits: const [DogTrait.friendly],
      ownerId: 'mari',
    ),
    Dog(
      id: 'rex',
      name: 'Rex',
      breed: 'retriever',
      sex: Sex.male,
      birthDate: DateTime(now.year - 3, 2, 10),
      photo: Photos.rex,
      size: DogSize.large,
      traits: const [DogTrait.energetic],
      ownerId: 'karl',
    ),
    Dog(
      id: 'bella',
      name: 'Bella',
      breed: 'goldenRetriever',
      sex: Sex.female,
      birthDate: DateTime(now.year - 1, now.month, 1),
      photo: Photos.bella,
      size: DogSize.medium,
      traits: const [DogTrait.calm],
      ownerId: 'liis',
    ),
    Dog(
      id: 'charlie',
      name: 'Charlie',
      breed: 'beagle',
      sex: Sex.male,
      birthDate: DateTime(now.year - 4, 6, 3),
      photo: Photos.charlie,
      size: DogSize.medium,
      traits: const [DogTrait.social],
      ownerId: 'peeter',
    ),
    Dog(
      id: 'max',
      name: 'Max',
      breed: 'pug',
      sex: Sex.male,
      birthDate: DateTime(now.year - 5, 3, 1),
      photo: Photos.max,
      size: DogSize.small,
      traits: const [DogTrait.calm],
      ownerId: 'kati',
    ),
    Dog(
      id: 'kusti',
      name: 'Kusti',
      breed: 'jackRussell',
      sex: Sex.male,
      birthDate: DateTime(now.year - 2, 8, 1),
      photo: Photos.kusti,
      size: DogSize.small,
      traits: const [DogTrait.energetic],
      ownerId: 'anu',
    ),
    Dog(
      id: 'pontu',
      name: 'Pontu',
      breed: 'corgi',
      sex: Sex.male,
      birthDate: DateTime(now.year - 1, 1, 1),
      photo: Photos.pontu,
      size: DogSize.small,
      traits: const [DogTrait.playful],
      ownerId: 'jaan',
    ),
    Dog(
      id: 'miki',
      name: 'Miki',
      breed: 'corgi',
      sex: Sex.female,
      birthDate: DateTime(now.year - 3, 9, 1),
      photo: Photos.miki,
      size: DogSize.medium,
      traits: const [DogTrait.calm],
      ownerId: 'eva',
    ),
  ];

  List<Person> get people => [
    Person(
      id: 'mari',
      name: 'Mari',
      avatar: Photos.luna,
      dogId: 'luna',
      friendSince: DateTime(now.year, now.month - 2, 1),
      bio: 'Kõige paremad õhtud mööduvad värskes õhus. Ootame jalutussõpru!',
      traits: const [DogTrait.friendly, DogTrait.calm],
      activity: FriendActivity.plannedToday,
      activityParkId: 'politseiaia',
    ),
    Person(
      id: 'karl',
      name: 'Karl',
      avatar: Photos.rex,
      dogId: 'rex',
      friendSince: DateTime(now.year, now.month - 1, 1),
      bio: 'Rex jookseb kiiremini kui mina, aga ootab alati järele.',
      traits: const [DogTrait.energetic, DogTrait.social],
      activity: FriendActivity.seenYesterday,
      activityParkId: 'karjamaa',
    ),
    Person(
      id: 'liis',
      name: 'Liis',
      avatar: Photos.bella,
      dogId: 'bella',
      friendSince: DateTime(now.year, now.month, 1),
      bio: 'Bella on rahulik ja armastab pikki jalutuskäike.',
      traits: const [DogTrait.calm],
      activity: FriendActivity.lookingForCalmFriends,
    ),
    Person(
      id: 'peeter',
      name: 'Peeter',
      avatar: Photos.charlie,
      dogId: 'charlie',
      friendSince: DateTime(now.year, now.month - 3, 1),
      bio: 'Matkarajad ja metsaonnid. Charlie tuleb alati kaasa.',
      traits: const [DogTrait.social],
    ),
    const Person(id: 'kati', name: 'Kati', avatar: Photos.max, dogId: 'max'),
    // Dog owners the user meets in the parks but is not friends with yet.
    const Person(
      id: 'anu',
      name: 'Anu',
      avatar: Photos.kusti,
      dogId: 'kusti',
      bio: 'Kusti on terve päeva liikumises. Otsime energilisi mängukaaslasi.',
      traits: [DogTrait.energetic],
    ),
    const Person(
      id: 'jaan',
      name: 'Jaan',
      avatar: Photos.pontu,
      dogId: 'pontu',
      bio: 'Pontu on uudishimulik ja sõbralik. Käime iga õhtu Tiigiveski pargis.',
      traits: [DogTrait.playful, DogTrait.friendly],
    ),
    const Person(
      id: 'eva',
      name: 'Eva',
      avatar: Photos.miki,
      dogId: 'miki',
      bio: 'Miki on rahulik ja tark. Meile meeldivad vaiksed hommikused jalutuskäigud.',
      traits: [DogTrait.calm],
    ),
  ];

  /// People the user is friends with (in the order of the friends list).
  List<String> get friendIds => const ['mari', 'karl', 'liis', 'peeter', 'kati'];

  /// People who have sent the user a friend request.
  List<String> get friendRequestIds => const ['eva'];

  List<Park> get parks => const [
    Park(
      id: 'politseiaia',
      name: 'Politseiaia koertepark',
      shortName: 'Politseiaia',
      district: 'Kesklinn',
      location: LatLng(59.4334, 24.7357),
      photo: Photos.parkPolitseiaia,
      distanceKm: 1.2,
      rating: 4.8,
      reviewCount: 32,
      visitorDogIds: ['luna', 'rex', 'bella', 'charlie', 'max', 'kusti'],
      plannedTonight: 2,
      friendsHere: 3,
      friendName: 'Peeter',
      fenced: true,
      water: true,
      smallDogArea: true,
      benches: true,
      lit: true,
    ),
    Park(
      id: 'tiigiveski',
      name: 'Tiigiveski koertepark',
      shortName: 'Tiigiveski',
      district: 'Kristiine',
      location: LatLng(59.4195, 24.7232),
      photo: Photos.dogsRunning,
      distanceKm: 2.6,
      rating: 4.5,
      reviewCount: 14,
      visitorDogIds: ['pontu', 'miki', 'kusti'],
      fenced: true,
    ),
    Park(
      id: 'karjamaa',
      name: 'Karjamaa koertepark',
      shortName: 'Karjamaa',
      district: 'Põhja-Tallinn',
      location: LatLng(59.4545, 24.7118),
      photo: Photos.parkKarjamaa,
      distanceKm: 3.4,
      rating: 4.8,
      reviewCount: 18,
      visitorDogIds: ['pontu', 'miki'],
      friendsHere: 1,
      seaside: true,
      water: true,
      swimming: true,
      hasAlert: true,
    ),
    Park(
      id: 'hiiu',
      name: 'Hiiu koertepark',
      shortName: 'Hiiu',
      district: 'Nõmme',
      location: LatLng(59.3858, 24.6908),
      photo: Photos.collie,
      distanceKm: 8.2,
      rating: 4.6,
      reviewCount: 9,
      visitorDogIds: [],
      fenced: true,
      lit: true,
    ),
  ];

  Set<String> get favoriteParkIds => {'politseiaia', 'tiigiveski', 'karjamaa'};

  List<Place> get places => const [
    Place(
      id: 'kalamaja-kiri',
      name: 'Kohvik Kalamaja Kiri',
      category: PlaceCategory.cafe,
      district: 'Kalamaja',
      location: LatLng(59.4446, 24.7356),
      photo: Photos.cafe,
      distanceKm: 1.2,
      recommendedBy: 'Mari',
      likes: 48,
    ),
    Place(
      id: 'pirita-trail',
      name: 'Pirita metsarada',
      category: PlaceCategory.trail,
      district: 'Pirita',
      location: LatLng(59.4690, 24.8460),
      photo: Photos.dogsRunning,
      distanceKm: 4.8,
      recommendedBy: 'Peeter',
      likes: 31,
    ),
    Place(
      id: 'kopli-beach',
      name: 'Kopli koerte ujumiskoht',
      category: PlaceCategory.beach,
      district: 'Kopli',
      location: LatLng(59.4625, 24.6705),
      photo: Photos.rex,
      distanceKm: 3.1,
      likes: 12,
    ),
    Place(
      id: 'kapakoda',
      name: 'Käpakoda',
      category: PlaceCategory.service,
      district: 'Kadriorg',
      location: LatLng(59.4385, 24.7705),
      photo: Photos.groomer,
      distanceKm: 0.3,
      rating: 4.9,
    ),
    Place(
      id: 'kadrioru-kliinik',
      name: 'Kadrioru loomakliinik',
      category: PlaceCategory.vet,
      district: 'Kadriorg',
      location: LatLng(59.4318, 24.7580),
      photo: Photos.miki,
      distanceKm: 1.0,
      rating: 4.7,
    ),
    Place(
      id: 'telliskivi-kohvik',
      name: 'Telliskivi koerakohvik',
      category: PlaceCategory.cafe,
      district: 'Telliskivi',
      location: LatLng(59.4400, 24.7290),
      photo: Photos.cafeSign,
      distanceKm: 1.6,
      recommendedBy: 'Liis',
      likes: 22,
    ),
  ];

  List<Service> get services => const [
    Service(
      id: 'kapakoda',
      name: 'Käpakoda',
      kind: ServiceKind.grooming,
      district: 'Kadriorg',
      location: LatLng(59.4385, 24.7705),
      photo: Photos.groomer,
      headline: 'Rahulik hoolitsus',
      description: 'Pesu, kammimine ja küünte lõikus. Tutvume iga koeraga tema tempos.',
      offers: [
        ServiceOffer(name: 'Pesu ja kammimine', minutes: 60, price: 35, priceIsFrom: true),
        ServiceOffer(name: 'Küünte lõikus', minutes: 15, price: 12),
      ],
      distanceKm: 0.3,
      rating: 4.9,
      reviewCount: 87,
    ),
    Service(
      id: 'monus-samm',
      name: 'Mõnus samm',
      kind: ServiceKind.training,
      district: 'Kesklinn',
      location: LatLng(59.4310, 24.7480),
      photo: Photos.dogsRunning,
      headline: 'Väikesed grupid',
      description: 'Väikesed grupid ja rahulik tempo. Harjutame koos argipäeva oskusi.',
      offers: [
        ServiceOffer(name: 'Rühmatreening', minutes: 60, price: 20, priceIsFrom: true),
        ServiceOffer(name: 'Kutsikakool', minutes: 45, price: 18),
      ],
      distanceKm: 1.4,
      rating: 4.8,
      reviewCount: 41,
    ),
    Service(
      id: 'hea-kutsu',
      name: 'Hea Kutsu koerakool',
      kind: ServiceKind.training,
      district: 'Nõmme',
      location: LatLng(59.3890, 24.6850),
      photo: Photos.miki,
      headline: 'Kogenud treenerid',
      description: 'Individuaaltunnid ja rühmad igas vanuses koertele.',
      offers: [
        ServiceOffer(name: 'Individuaaltund', minutes: 45, price: 25, priceIsFrom: true),
        ServiceOffer(name: 'Rühmatreening', minutes: 60, price: 30),
      ],
      distanceKm: 7.9,
      rating: 4.7,
      reviewCount: 53,
    ),
    Service(
      id: 'kadrioru-kliinik',
      name: 'Kadrioru loomakliinik',
      kind: ServiceKind.clinic,
      district: 'Kadriorg',
      location: LatLng(59.4318, 24.7580),
      photo: Photos.puppy,
      headline: 'Hoolivad arstid',
      description: 'Üldkontroll, vaktsineerimine ja nõustamine.',
      offers: [
        ServiceOffer(name: 'Üldkontroll', minutes: 30, price: 39),
        ServiceOffer(name: 'Vaktsineerimine', minutes: 20, price: 29, priceIsFrom: true),
      ],
      distanceKm: 1.0,
      rating: 4.7,
      reviewCount: 120,
      discountPercent: 10,
    ),
  ];

  List<Product> get products => const [
    Product(name: 'Kaerahelbe maiused', price: 6.90, discountPercent: 15, photo: Photos.bones),
    Product(name: 'Sünnipäevakook', price: 14.50, discountPercent: 10, photo: Photos.treats),
  ];

  List<Visit> get visits => [
    Visit(
      id: 'v1',
      parkId: 'politseiaia',
      dogId: myDogId,
      start: _today(17),
      end: _today(18),
      status: VisitStatus.planned,
      message: 'Ootame rahulikke mängusõpru!',
    ),
    Visit(
      id: 'v2',
      parkId: 'karjamaa',
      dogId: myDogId,
      start: _daysAgo(2, 16),
      end: _daysAgo(2, 16, 45),
      status: VisitStatus.done,
      rating: VisitRating.veryGood,
    ),
    Visit(
      id: 'v3',
      parkId: 'hiiu',
      dogId: myDogId,
      start: _daysAgo(5, 11),
      end: _daysAgo(5, 12),
      status: VisitStatus.done,
      rating: VisitRating.good,
    ),
    Visit(
      id: 'v4',
      parkId: 'politseiaia',
      dogId: myDogId,
      start: _daysAgo(7, 18),
      end: _daysAgo(7, 18, 35),
      status: VisitStatus.done,
      rating: VisitRating.veryGood,
    ),
  ];

  Map<String, List<Review>> get reviews => const {
    'politseiaia': [
      Review(ownerName: 'Mari', dogName: 'Luna', score: 5, text: 'Mõnus suur ala! Vesi olemas ja aed terve.'),
      Review(ownerName: 'Karl', dogName: 'Rex', score: 4, text: 'Õhtul tore seltskond, pärast vihma porine.'),
      Review(ownerName: 'Kristofer', dogName: 'Freddy', score: 5, text: 'Väikeste koerte ala oli väga mõnus.'),
    ],
  };

  List<Conversation> get conversations => [
    Conversation(
      personId: 'mari',
      messages: [
        Message(fromMe: false, text: 'Tere! Kas Freddy tuleb täna ka parki?', time: _today(12, 40)),
        Message(fromMe: true, text: 'Jaa! Oleme Politseiaia pargis umbes kell 17.', time: _today(12, 41)),
        Message(fromMe: false, text: 'Sobib, näeme kell viis!', time: _today(12, 42)),
      ],
      sharedPlanParkId: 'politseiaia',
      sharedPlanTime: _today(17),
    ),
    Conversation(
      personId: 'karl',
      messages: [Message(fromMe: false, text: 'Kas täna Karjamaale?', time: _daysAgo(1, 19, 5))],
    ),
    Conversation(
      personId: 'liis',
      messages: [Message(fromMe: false, text: 'Aitäh toreda mängu eest!', time: _daysAgo(4, 20))],
    ),
  ];

  List<AppNotification> get notifications => [
    AppNotification(
      type: NotificationType.friendPlan,
      personId: 'mari',
      parkId: 'politseiaia',
      start: _today(17),
      end: _today(18),
    ),
    const AppNotification(type: NotificationType.friendRequest, personId: 'eva'),
    const AppNotification(type: NotificationType.parkAlert, parkId: 'karjamaa'),
    const AppNotification(type: NotificationType.message, personId: 'mari', text: 'Sobib, näeme kell viis!'),
  ];

  List<Booking> get bookings => [
    Booking(
      id: 'b1',
      serviceId: 'kapakoda',
      offer: services.first.offers.first,
      dogId: myDogId,
      time: _inDays(2, 13),
      note: 'Esimene külastus, alguses veidi arg.',
    ),
    Booking(id: 'b0', serviceId: 'kapakoda', offer: services.first.offers.last, dogId: myDogId, time: _daysAgo(20, 10)),
  ];

  List<Vaccination> get vaccinations => [
    Vaccination(name: 'Marutaud', date: _daysAgo(80, 10), nextDue: _inDays(285, 10), hasDocument: true),
    Vaccination(name: 'Kompleksvaktsiin', date: _daysAgo(80, 10), nextDue: _inDays(285, 10), hasDocument: true),
  ];

  List<VetVisit> get vetVisits => [VetVisit(title: 'Üldkontroll', date: _daysAgo(27, 9), weightKg: 12)];

  /// Photos in Freddy's album.
  List<String> get dogPhotos => const [Photos.freddy, Photos.dogsRunning, Photos.parkPolitseiaia, Photos.puppy];

  List<FeedPost> get feed => const [
    FeedPost(
      personId: 'mari',
      action: PostAction.recommends,
      hoursAgo: 2,
      placeId: 'kalamaja-kiri',
      amenities: [Amenity.dogsInside, Amenity.waterBowl, Amenity.dogTreat],
      text: 'Freddy sai kohe kausi vett ja küpsise. Terrassil on varju ka keskpäeval.',
      likes: 48,
      comments: 6,
      detail: 'avatud 21-ni',
    ),
    FeedPost(
      personId: 'peeter',
      action: PostAction.addedPlace,
      hoursAgo: 26,
      placeId: 'pirita-trail',
      amenities: [Amenity.offLeash, Amenity.stream, Amenity.shade],
      text: 'Hommikuti vaikne, palju varju ja oja, kus koer saab juua.',
      likes: 48,
      comments: 6,
      detail: 'rihmata ala',
    ),
  ];

  // ---------------------------------------------------------------------------
  // Käpad: history, challenges, partner shops and coupons
  // ---------------------------------------------------------------------------

  /// Everything Kristofer has earned and spent in the last month. The sum is the balance
  /// the app starts with (320 paws).
  List<PawEntry> get pawHistory => [
    PawEntry(reason: PawReason.walk, amount: 10, time: _today(8, 40), detail: 'Kadrioru park'),
    PawEntry(reason: PawReason.streak, amount: 5, time: _today(8, 41), detail: '5'),
    PawEntry(reason: PawReason.checkIn, amount: 5, time: _daysAgo(1, 18, 10), detail: 'Politseiaia koerapark'),
    PawEntry(reason: PawReason.walk, amount: 10, time: _daysAgo(1, 17, 30), detail: 'Politseiaia koerapark'),
    PawEntry(reason: PawReason.review, amount: 5, time: _daysAgo(2, 19), detail: 'Tiigiveski koerapark'),
    PawEntry(reason: PawReason.walk, amount: 10, time: _daysAgo(2, 16), detail: 'Tiigiveski koerapark'),
    PawEntry(reason: PawReason.redeem, amount: -60, time: _daysAgo(3, 12), detail: 'Käpa Pagarikoda · Maiusekarp'),
    PawEntry(reason: PawReason.booking, amount: 20, time: _daysAgo(3, 11), detail: 'Käpakoda'),
    PawEntry(reason: PawReason.challenge, amount: 50, time: _daysAgo(4, 9), detail: '5 jalutuskäiku nädalas'),
    PawEntry(reason: PawReason.newPlace, amount: 15, time: _daysAgo(5, 18), detail: 'Kohvik Kalamaja Kiri'),
    PawEntry(reason: PawReason.walk, amount: 10, time: _daysAgo(6, 17), detail: 'Karjamaa koerapark'),
    PawEntry(reason: PawReason.checkIn, amount: 5, time: _daysAgo(7, 17), detail: 'Karjamaa koerapark'),
    PawEntry(reason: PawReason.friendJoins, amount: 25, time: _daysAgo(8, 10), detail: 'Mari'),
    PawEntry(reason: PawReason.walk, amount: 10, time: _daysAgo(11, 18), detail: 'Politseiaia koerapark'),
    PawEntry(reason: PawReason.review, amount: 5, time: _daysAgo(13, 20), detail: 'Käpakoda'),
    PawEntry(reason: PawReason.challenge, amount: 50, time: _daysAgo(14, 9), detail: '5 jalutuskäiku nädalas'),
    PawEntry(reason: PawReason.friendJoins, amount: 25, time: _daysAgo(16, 12), detail: 'Karl'),
    PawEntry(reason: PawReason.booking, amount: 20, time: _daysAgo(18, 15), detail: 'Mõnus samm'),
    PawEntry(reason: PawReason.newPlace, amount: 15, time: _daysAgo(20, 13), detail: 'Pirita matkarada'),
    PawEntry(reason: PawReason.walk, amount: 10, time: _daysAgo(22, 17), detail: 'Tiigiveski koerapark'),
    PawEntry(reason: PawReason.walk, amount: 10, time: _daysAgo(25, 18), detail: 'Politseiaia koerapark'),
    PawEntry(reason: PawReason.challenge, amount: 50, time: _daysAgo(28, 9), detail: '5 jalutuskäiku nädalas'),
    PawEntry(reason: PawReason.newPlace, amount: 15, time: _daysAgo(30, 14), detail: 'Kadrioru park'),
  ];

  /// This week's challenges (Kuidas teenida → Nädala väljakutsed).
  List<PawChallenge> get challenges => const [
    PawChallenge(key: 'walks', icon: KappIcons.footprints, done: 3, goal: 5, reward: 50),
    PawChallenge(key: 'parks', icon: KappIcons.trees, done: 1, goal: 2, reward: 30),
    PawChallenge(key: 'invite', icon: KappIcons.userPlus, done: 0, goal: 1, reward: 25),
    PawChallenge(key: 'review', icon: KappIcons.star, done: 1, goal: 1, reward: 10),
  ];

  /// The first shops that accept Käpad.
  List<PartnerShop> get shops => const [
    PartnerShop(
      id: 'kapa-pagarikoda',
      name: 'Käpa Pagarikoda',
      kind: ShopKind.bakery,
      district: 'Telliskivi',
      address: 'Telliskivi 60a, Tallinn',
      hours: 'T–P 9–18',
      description: 'Koerte pagariäri: kaeraküpsised, maiusekarbid ja sünnipäevatordid ilma suhkruta.',
      icon: KappIcons.cookie,
      colorIndex: 0,
      distanceKm: 1.1,
      rating: 4.9,
      photo: Photos.treats,
      items: [
        ShopItem(
          id: 'kupsis',
          name: 'Kaerahelbeküpsis',
          description: 'Üks suur küpsis kohe kaasa.',
          pawPrice: 25,
          worth: 2,
          icon: KappIcons.cookie,
        ),
        ShopItem(
          id: 'maiusekarp',
          name: 'Maiusekarp (10 tk)',
          description: 'Segu kõige populaarsematest maiustest.',
          pawPrice: 60,
          worth: 6.9,
          icon: KappIcons.gift,
        ),
        ShopItem(
          id: 'kook',
          name: 'Sünnipäevakook',
          description: 'Väike kook kanaliha ja porgandiga. Telli päev ette.',
          pawPrice: 140,
          worth: 14.5,
          icon: KappIcons.sparkles,
        ),
      ],
    ),
    PartnerShop(
      id: 'karvane-koht',
      name: 'Karvane Kõht',
      kind: ShopKind.petStore,
      district: 'Kalamaja',
      address: 'Kotzebue 9, Tallinn',
      hours: 'E–L 10–19',
      description: 'Väike lemmikloomapood Kalamajas: kohalikud maiused, rihmad ja mänguasjad.',
      icon: KappIcons.shoppingBag,
      colorIndex: 4,
      distanceKm: 0.8,
      rating: 4.8,
      items: [
        ShopItem(
          id: 'narimispulgad',
          name: 'Närimispulgad (3 tk)',
          description: 'Kuivatatud veiseliha, ilma lisaaineteta.',
          pawPrice: 40,
          worth: 4.5,
          icon: KappIcons.bone,
        ),
        ShopItem(
          id: 'pall',
          name: 'Ujuv mängupall',
          description: 'Kummist pall, mis ei upu. Sobib keskmistele koertele.',
          pawPrice: 80,
          worth: 8.9,
          icon: KappIcons.dog,
        ),
        ShopItem(
          id: 'helkurrihm',
          name: 'Helkurrihm',
          description: '150 cm, helendav õmblus pimedaks ajaks.',
          pawPrice: 150,
          worth: 16,
          icon: KappIcons.sparkles,
        ),
      ],
    ),
    PartnerShop(
      id: 'kalamaja-kiri',
      name: 'Kohvik Kalamaja Kiri',
      kind: ShopKind.cafe,
      district: 'Kalamaja',
      address: 'Soo 22, Tallinn',
      hours: 'Iga päev 8–21',
      description: 'Koertega oodatud kohvik. Koerale vesi ja küpsis, inimesele kohv ja terrass.',
      icon: KappIcons.coffee,
      colorIndex: 1,
      distanceKm: 1.2,
      rating: 4.7,
      photo: Photos.cafe,
      items: [
        ShopItem(
          id: 'puppuccino',
          name: 'Puppuccino koerale',
          description: 'Vahukoor laktoosivabast piimast.',
          pawPrice: 20,
          worth: 2,
          icon: KappIcons.droplet,
        ),
        ShopItem(
          id: 'kohv',
          name: 'Kohv omanikule',
          description: 'Iga kohvijook menüüst.',
          pawPrice: 30,
          worth: 3.2,
          icon: KappIcons.coffee,
        ),
        ShopItem(
          id: 'brunch',
          name: 'Pühapäeva brunch',
          description: 'Brunch omanikule ja maiusekauss koerale.',
          pawPrice: 120,
          worth: 15,
          icon: KappIcons.heart,
        ),
      ],
    ),
    PartnerShop(
      id: 'rihm-ja-rakmed',
      name: 'Rihm & Rakmed',
      kind: ShopKind.petStore,
      district: 'Kesklinn',
      address: 'Tartu mnt 14, Tallinn',
      hours: 'E–P 10–20',
      description: 'Kõik jalutuskäiguks: rihmad, rakmed, kotid ja joogikausid.',
      icon: KappIcons.store,
      colorIndex: 3,
      distanceKm: 1.6,
      rating: 4.6,
      isNew: true,
      items: [
        ShopItem(
          id: 'kotid',
          name: 'Kakakotid (4 rulli)',
          description: 'Lagunevad kotid, 60 tk.',
          pawPrice: 30,
          worth: 3.5,
          icon: KappIcons.trash,
        ),
        ShopItem(
          id: 'kauss',
          name: 'Kokkupandav joogikauss',
          description: 'Mahub taskusse, 350 ml.',
          pawPrice: 70,
          worth: 7.9,
          icon: KappIcons.droplet,
        ),
        ShopItem(
          id: 'rakmed',
          name: 'Pehmed rakmed',
          description: 'Ei hõõru, suurused XS–L.',
          pawPrice: 220,
          worth: 24.9,
          icon: KappIcons.heart,
        ),
      ],
    ),
  ];

  /// The coupon Kristofer got three days ago and has not used yet.
  List<Redemption> get redemptions => [
    Redemption(id: 'r1', shopId: 'kapa-pagarikoda', itemId: 'maiusekarp', code: 'KAPP-7Q4M', time: _daysAgo(3, 12)),
  ];
}
