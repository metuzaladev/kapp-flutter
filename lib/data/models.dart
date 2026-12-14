import 'package:latlong2/latlong.dart';

// Data classes of the app. They hold plain data only; texts that depend on the language
// are built in the widgets with translation keys (for example `traits.friendly`).

/// Kinds of places on the map. Each has its own pin colour and icon.
enum PlaceCategory { park, cafe, beach, service, vet, trail }

/// Character traits shown as chips on dog and friend profiles.
enum DogTrait { friendly, playful, shy, calm, energetic, social }

/// Dog size, used by the visitor list and the park filters.
enum DogSize { small, medium, large }

enum Sex { male, female }

class Park {
  const Park({
    required this.id,
    required this.name,
    required this.shortName,
    required this.district,
    required this.location,
    required this.photo,
    required this.distanceKm,
    required this.rating,
    required this.reviewCount,
    required this.visitorDogIds,
    this.plannedTonight = 0,
    this.friendsHere = 0,
    this.friendName,
    this.fenced = false,
    this.seaside = false,
    this.water = false,
    this.smallDogArea = false,
    this.swimming = false,
    this.lit = false,
    this.benches = false,
    this.hasAlert = false,
  });

  final String id;
  final String name;

  /// Name without "koertepark", used in sentences like "Politseiaia pargis".
  final String shortName;
  final String district;
  final LatLng location;
  final String photo;
  final double distanceKm;
  final double rating;
  final int reviewCount;

  /// Dogs that have marked themselves present right now.
  final List<String> visitorDogIds;
  final int plannedTonight;
  final int friendsHere;

  /// A friend who has a plan for this park today (shown on the home screen).
  final String? friendName;

  // Features used by the tag on the photo, "Hea teada" and the filters.
  final bool fenced;
  final bool seaside;
  final bool water;
  final bool smallDogArea;
  final bool swimming;
  final bool lit;
  final bool benches;

  /// Whether there is a warning from the community today.
  final bool hasAlert;

  int get dogsNow => visitorDogIds.length;
}

/// A dog-friendly place recommended by the community (café, beach, trail, groomer…).
class Place {
  const Place({
    required this.id,
    required this.name,
    required this.category,
    required this.district,
    required this.location,
    required this.photo,
    required this.distanceKm,
    this.recommendedBy,
    this.likes = 0,
    this.rating,
  });

  final String id;
  final String name;
  final PlaceCategory category;
  final String district;
  final LatLng location;
  final String photo;
  final double distanceKm;
  final String? recommendedBy;
  final int likes;
  final double? rating;
}

class Dog {
  const Dog({
    required this.id,
    required this.name,
    required this.breed,
    required this.sex,
    required this.birthDate,
    required this.photo,
    required this.size,
    this.weightKg,
    this.traits = const [],
    this.tagline = '',
    this.bio = '',
    this.ownerId,
  });

  final String id;
  final String name;

  /// A key from `breeds.*` in the translations, or the breed the user typed in.
  final String breed;
  final Sex sex;
  final DateTime birthDate;
  final String photo;
  final DogSize size;
  final double? weightKg;
  final List<DogTrait> traits;
  final String tagline;
  final String bio;

  /// null means the dog belongs to the signed-in user.
  final String? ownerId;

  Dog copyWith({String? name, String? breed, Sex? sex, DateTime? birthDate, double? weightKg, String? bio}) {
    return Dog(
      id: id,
      name: name ?? this.name,
      breed: breed ?? this.breed,
      sex: sex ?? this.sex,
      birthDate: birthDate ?? this.birthDate,
      photo: photo,
      size: size,
      weightKg: weightKg ?? this.weightKg,
      traits: traits,
      tagline: tagline,
      bio: bio ?? this.bio,
      ownerId: ownerId,
    );
  }
}

/// What a friend is up to, shown under their name in the friends list.
enum FriendActivity { plannedToday, seenYesterday, lookingForCalmFriends }

/// How the user and another person are connected, see `AppState.friendshipWith`.
enum Friendship {
  /// Not friends, no request either way: the profile shows "Saada sõbrakutse".
  none,

  /// The user sent a request and waits for an answer.
  requestSent,

  /// The other person sent a request to the user.
  requestReceived,

  friends,
}

/// Another dog owner in the community.
class Person {
  const Person({
    required this.id,
    required this.name,
    required this.avatar,
    required this.dogId,
    this.friendSince,
    this.bio = '',
    this.traits = const [],
    this.activity,
    this.activityParkId,
  });

  final String id;
  final String name;
  final String avatar;
  final String dogId;
  final DateTime? friendSince;
  final String bio;
  final List<DogTrait> traits;
  final FriendActivity? activity;
  final String? activityParkId;

  /// The same person after a friend request was accepted on [date].
  Person befriendedOn(DateTime date) => Person(
    id: id,
    name: name,
    avatar: avatar,
    dogId: dogId,
    friendSince: date,
    bio: bio,
    traits: traits,
    activity: activity,
    activityParkId: activityParkId,
  );
}

/// The signed-in user.
class Profile {
  const Profile({
    required this.name,
    required this.email,
    required this.region,
    required this.bio,
    required this.interests,
  });

  final String name;
  final String email;
  final String region;
  final String bio;
  final Set<String> interests;

  Profile copyWith({String? name, String? email, String? region, String? bio, Set<String>? interests}) {
    return Profile(
      name: name ?? this.name,
      email: email ?? this.email,
      region: region ?? this.region,
      bio: bio ?? this.bio,
      interests: interests ?? this.interests,
    );
  }
}

enum VisitStatus { planned, active, done }

/// How the visit went (Visit / Add Review).
enum VisitRating { veryGood, good, poor }

/// The mood chosen when checking in.
enum VisitMood { play, calm, meet }

class Visit {
  const Visit({
    required this.id,
    required this.parkId,
    required this.dogId,
    required this.start,
    required this.end,
    required this.status,
    this.rating,
    this.message = '',
  });

  final String id;
  final String parkId;
  final String dogId;
  final DateTime start;
  final DateTime end;
  final VisitStatus status;
  final VisitRating? rating;
  final String message;

  Duration get duration => end.difference(start);

  Visit copyWith({VisitStatus? status, VisitRating? rating, DateTime? end}) {
    return Visit(
      id: id,
      parkId: parkId,
      dogId: dogId,
      start: start,
      end: end ?? this.end,
      status: status ?? this.status,
      rating: rating ?? this.rating,
      message: message,
    );
  }
}

class Review {
  const Review({required this.ownerName, required this.dogName, required this.score, required this.text});

  final String ownerName;
  final String dogName;
  final int score;
  final String text;
}

class Message {
  const Message({required this.fromMe, required this.text, required this.time});

  final bool fromMe;
  final String text;
  final DateTime time;
}

class Conversation {
  const Conversation({required this.personId, required this.messages, this.sharedPlanParkId, this.sharedPlanTime});

  final String personId;
  final List<Message> messages;

  /// A walk both people have planned together ("Ühine mänguplaan").
  final String? sharedPlanParkId;
  final DateTime? sharedPlanTime;

  Message get last => messages.last;

  Conversation withMessage(Message message) => Conversation(
    personId: personId,
    messages: [...messages, message],
    sharedPlanParkId: sharedPlanParkId,
    sharedPlanTime: sharedPlanTime,
  );
}

enum NotificationType { friendPlan, friendRequest, parkAlert, message }

class AppNotification {
  const AppNotification({required this.type, this.personId, this.parkId, this.start, this.end, this.text});

  final NotificationType type;
  final String? personId;
  final String? parkId;
  final DateTime? start;
  final DateTime? end;

  /// Message text for [NotificationType.message].
  final String? text;

  bool get isAboutFriends => type == NotificationType.friendPlan || type == NotificationType.friendRequest;
}

class ServiceOffer {
  const ServiceOffer({required this.name, required this.minutes, required this.price, this.priceIsFrom = false});

  final String name;
  final int minutes;
  final double price;
  final bool priceIsFrom;
}

/// The kind of a service, also the filter chips on Services / Discover. `other` is for
/// services the user adds that are none of the three, e.g. a dog hotel or a pet shop.
enum ServiceKind { grooming, training, clinic, other }

class Service {
  const Service({
    required this.id,
    required this.name,
    required this.kind,
    required this.district,
    required this.location,
    required this.photo,
    required this.headline,
    required this.description,
    required this.offers,
    required this.distanceKm,
    required this.rating,
    required this.reviewCount,
    this.discountPercent = 15,
    this.addedByUser = false,
  });

  final String id;
  final String name;
  final ServiceKind kind;
  final String district;
  final LatLng location;
  final String photo;

  /// Short title above the description, e.g. "Rahulik hoolitsus".
  final String headline;
  final String description;
  final List<ServiceOffer> offers;
  final double distanceKm;
  final double rating;
  final int reviewCount;
  final int discountPercent;

  /// A service the user added because it was missing from the list. It is not a Käpp
  /// partner yet, so it has no offers and cannot be booked.
  final bool addedByUser;

  /// The cheapest offer. Only partner services have offers, see [addedByUser].
  double get priceFrom => offers.map((o) => o.price).reduce((a, b) => a < b ? a : b);
}

class Booking {
  const Booking({
    required this.id,
    required this.serviceId,
    required this.offer,
    required this.dogId,
    required this.time,
    this.note = '',
  });

  final String id;
  final String serviceId;
  final ServiceOffer offer;
  final String dogId;
  final DateTime time;
  final String note;

  bool isPast(DateTime now) => time.isBefore(now);
}

class Vaccination {
  const Vaccination({
    required this.name,
    required this.date,
    this.nextDue,
    this.hasDocument = false,
    this.remind = true,
  });

  final String name;
  final DateTime date;
  final DateTime? nextDue;
  final bool hasDocument;
  final bool remind;
}

class VetVisit {
  const VetVisit({required this.title, required this.date, this.clinic = '', this.notes = '', this.weightKg});

  final String title;
  final DateTime date;
  final String clinic;
  final String notes;
  final double? weightKg;
}

class Product {
  const Product({required this.name, required this.price, required this.discountPercent, required this.photo});

  final String name;
  final double price;
  final int discountPercent;
  final String photo;
}

/// Amenities of a recommended place (chips on a feed post and on Suggest Place).
enum Amenity { dogsInside, waterBowl, dogTreat, terrace, fenced, offLeash, stream, shade }

/// What the author of a feed post did.
enum PostAction { recommends, addedPlace }

class FeedPost {
  const FeedPost({
    required this.personId,
    required this.action,
    required this.hoursAgo,
    required this.placeId,
    required this.amenities,
    required this.text,
    required this.likes,
    required this.comments,
    this.points = 15,
    this.detail = '',
  });

  final String personId;
  final PostAction action;
  final int hoursAgo;
  final String placeId;
  final List<Amenity> amenities;
  final String text;
  final int likes;
  final int comments;
  final int points;

  /// Extra info after the distance, e.g. "avatud 21-ni" (data, written by the author).
  final String detail;
}

// -----------------------------------------------------------------------------
// Käpad: history, weekly challenges and the partner shops where paws are spent
// -----------------------------------------------------------------------------

/// Why the user got (or spent) paws. Keys match `paws.reason.*` in the translations.
enum PawReason { walk, checkIn, review, newPlace, friendJoins, booking, streak, challenge, redeem }

/// One line in the Käpad history: + for earned paws, − for paws spent in a shop.
class PawEntry {
  const PawEntry({required this.reason, required this.amount, required this.time, this.detail = ''});

  final PawReason reason;
  final int amount;
  final DateTime time;

  /// The park, shop or friend the entry is about (data, not translated).
  final String detail;
}

/// A weekly challenge on the "Kuidas teenida" screen, e.g. 5 walks this week → +50 paws.
/// The key matches `earn.challenge.*` in the translations.
class PawChallenge {
  const PawChallenge({
    required this.key,
    required this.icon,
    required this.done,
    required this.goal,
    required this.reward,
  });

  final String key;
  final String icon;
  final int done;
  final int goal;
  final int reward;

  bool get isComplete => done >= goal;
}

/// What a partner shop sells. Keys match `shops.kind.*`.
enum ShopKind { petStore, bakery, cafe, grooming }

/// Something a partner shop gives for paws.
class ShopItem {
  const ShopItem({
    required this.id,
    required this.name,
    required this.description,
    required this.pawPrice,
    required this.worth,
    required this.icon,
  });

  final String id;
  final String name;
  final String description;
  final int pawPrice;

  /// What the item would cost in euros, shown as "väärtus 6,90 €".
  final double worth;
  final String icon;
}

/// A shop that accepts Käpad (Pood → Poed).
class PartnerShop {
  const PartnerShop({
    required this.id,
    required this.name,
    required this.kind,
    required this.district,
    required this.address,
    required this.hours,
    required this.description,
    required this.icon,
    required this.colorIndex,
    required this.distanceKm,
    required this.rating,
    required this.items,
    this.photo,
    this.isNew = false,
  });

  final String id;
  final String name;
  final ShopKind kind;
  final String district;
  final String address;
  final String hours;
  final String description;
  final String icon;

  /// Which reward colour (KappColors.rewardLevels) the shop's logo tile uses.
  final int colorIndex;
  final double distanceKm;
  final double rating;
  final List<ShopItem> items;
  final String? photo;

  /// Joined Käpp recently ("Uus").
  final bool isNew;

  int get cheapest => items.map((i) => i.pawPrice).reduce((a, b) => a < b ? a : b);
}

/// A coupon the user got for paws. The code is shown at the shop's till.
class Redemption {
  const Redemption({
    required this.id,
    required this.shopId,
    required this.itemId,
    required this.code,
    required this.time,
    this.used = false,
  });

  final String id;
  final String shopId;
  final String itemId;
  final String code;
  final DateTime time;
  final bool used;

  /// Coupons are valid for 30 days.
  DateTime get validUntil => time.add(const Duration(days: 30));
}

/// One report or suggestion the user has sent (see [AppState.sendReport]).
class SentReport {
  const SentReport({required this.kind, required this.about, required this.text, required this.sentAt});

  /// 'parkIssue', 'person', 'place' or 'park'.
  final String kind;

  /// The park id, person id or the name of the suggested place.
  final String about;
  final String text;
  final DateTime sentAt;
}
