class City {
  final String id;
  final String name;

  const City({required this.id, required this.name});

  factory City.fromJson(Map<String, dynamic> json) =>
      City(id: json['id'] as String, name: json['name'] as String);
}

class ShopSummary {
  final String id;
  final String name;
  final String description;
  final String address;
  final String? imageUrl;
  final City city;
  // Map coordinates — power the quick-booking nearest-shop sort. Nullable:
  // some shops (and the of-the-week endpoint) carry no location.
  final double? latitude;
  final double? longitude;
  final double ratingAvg;
  final int ratingCount;
  final bool isFeatured;
  // Subscription-tier weight (plan monthly price); higher = better placement
  // in the quick-booking recommendation. 0 when absent.
  final int tierRank;
  /// Flat IQD off each of two paired bookings when friends come together;
  /// drives the deal badge on the shop card. 0 = this shop isn't running it.
  final int referralDiscount;
  // Distance from the point passed to /shops/nearby. Server-measured, so the
  // client no longer needs every shop's coordinates to rank them. Null on
  // every other endpoint, which don't take a reference point.
  final double? distanceMeters;

  bool get hasLocation => latitude != null && longitude != null;
  bool get hasReferralDeal => referralDiscount > 0;

  const ShopSummary({
    required this.id,
    required this.name,
    required this.description,
    required this.address,
    required this.imageUrl,
    required this.city,
    this.latitude,
    this.longitude,
    required this.ratingAvg,
    required this.ratingCount,
    required this.isFeatured,
    this.tierRank = 0,
    this.referralDiscount = 0,
    this.distanceMeters,
  });

  factory ShopSummary.fromJson(Map<String, dynamic> json) => ShopSummary(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String,
        address: json['address'] as String,
        imageUrl: json['imageUrl'] as String?,
        city: City.fromJson(json['city'] as Map<String, dynamic>),
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
        // Null-safe: a missing/null rating from any endpoint must degrade to
        // a sensible default, never crash the whole shop card.
        ratingAvg: (json['ratingAvg'] as num?)?.toDouble() ?? 0,
        ratingCount: json['ratingCount'] as int? ?? 0,
        isFeatured: json['isFeatured'] as bool? ?? false,
        tierRank: json['tierRank'] as int? ?? 0,
        referralDiscount: json['referralDiscount'] as int? ?? 0,
        distanceMeters: (json['distanceMeters'] as num?)?.toDouble(),
      );
}

class Service {
  final String id;
  final String name;
  final int durationMin;
  final int price;
  // The standard "Haircut & Beard Trim" combo every shop carries; quick
  // booking preselects it.
  final bool isStandard;

  const Service({
    required this.id,
    required this.name,
    required this.durationMin,
    required this.price,
    this.isStandard = false,
  });

  factory Service.fromJson(Map<String, dynamic> json) => Service(
        id: json['id'] as String,
        name: json['name'] as String,
        durationMin: json['durationMin'] as int,
        price: json['price'] as int,
        isStandard: json['isStandard'] as bool? ?? false,
      );
}

class OpeningHour {
  final int weekday; // 0 = Sunday
  final int openMinute;
  final int closeMinute;

  const OpeningHour({
    required this.weekday,
    required this.openMinute,
    required this.closeMinute,
  });

  factory OpeningHour.fromJson(Map<String, dynamic> json) => OpeningHour(
        weekday: json['weekday'] as int,
        openMinute: json['openMinute'] as int,
        closeMinute: json['closeMinute'] as int,
      );
}

class Barber {
  final String id;
  final String name;

  const Barber({required this.id, required this.name});

  factory Barber.fromJson(Map<String, dynamic> json) =>
      Barber(id: json['id'] as String, name: json['name'] as String);
}

class SocialLinks {
  final String? instagram;
  final String? facebook;
  final String? tiktok;
  final String? snapchat;

  const SocialLinks({this.instagram, this.facebook, this.tiktok, this.snapchat});

  factory SocialLinks.fromJson(Map<String, dynamic> json) => SocialLinks(
        instagram: json['instagram'] as String?,
        facebook: json['facebook'] as String?,
        tiktok: json['tiktok'] as String?,
        snapchat: json['snapchat'] as String?,
      );

  bool get hasAny =>
      (instagram ?? facebook ?? tiktok ?? snapchat) != null;
}

class ShopDetail {
  final String id;
  final String name;
  final String description;
  final String address;
  final String phone;
  final String? imageUrl;
  final City city;
  final int utcOffsetMinutes;
  final double? latitude;
  final double? longitude;
  final String? locationLabel;
  final double ratingAvg;
  final int ratingCount;
  final bool isFeatured;
  /// Flat IQD off each of two paired bookings when friends come together.
  /// 0 means this shop isn't running the offer, and the app hides it entirely.
  final int referralDiscount;
  final SocialLinks social;
  final List<Service> services;
  final List<Barber> barbers;
  final List<OpeningHour> openingHours;

  bool get hasLocation => latitude != null && longitude != null;

  const ShopDetail({
    required this.id,
    required this.name,
    required this.description,
    required this.address,
    required this.phone,
    required this.imageUrl,
    required this.city,
    required this.utcOffsetMinutes,
    required this.latitude,
    required this.longitude,
    this.locationLabel,
    required this.ratingAvg,
    required this.ratingCount,
    required this.isFeatured,
    this.referralDiscount = 0,
    required this.social,
    required this.services,
    required this.barbers,
    required this.openingHours,
  });

  factory ShopDetail.fromJson(Map<String, dynamic> json) => ShopDetail(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String,
        address: json['address'] as String,
        phone: json['phone'] as String,
        imageUrl: json['imageUrl'] as String?,
        city: City.fromJson(json['city'] as Map<String, dynamic>),
        utcOffsetMinutes: json['utcOffsetMinutes'] as int,
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
        locationLabel: json['locationLabel'] as String?,
        ratingAvg: (json['ratingAvg'] as num?)?.toDouble() ?? 0,
        ratingCount: json['ratingCount'] as int? ?? 0,
        isFeatured: json['isFeatured'] as bool? ?? false,
        referralDiscount: json['referralDiscount'] as int? ?? 0,
        social: SocialLinks.fromJson(
            (json['social'] as Map<String, dynamic>?) ?? const {}),
        services: (json['services'] as List)
            .map((s) => Service.fromJson(s as Map<String, dynamic>))
            .toList(),
        barbers: ((json['barbers'] as List?) ?? const [])
            .map((b) => Barber.fromJson(b as Map<String, dynamic>))
            .toList(),
        openingHours: (json['openingHours'] as List)
            .map((h) => OpeningHour.fromJson(h as Map<String, dynamic>))
            .toList(),
      );
}

class Review {
  final String id;
  final int rating;
  final String comment;
  final String authorName;
  final DateTime createdAt;

  const Review({
    required this.id,
    required this.rating,
    required this.comment,
    required this.authorName,
    required this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) => Review(
        id: json['id'] as String,
        rating: json['rating'] as int,
        comment: json['comment'] as String,
        authorName: json['authorName'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class Slot {
  final int startMinute;
  final DateTime startsAt;

  const Slot({required this.startMinute, required this.startsAt});

  factory Slot.fromJson(Map<String, dynamic> json) => Slot(
        startMinute: json['startMinute'] as int,
        startsAt: DateTime.parse(json['startsAt'] as String),
      );
}

class ReservationShop {
  final String id;
  final String name;
  final String address;
  final String? imageUrl;
  final int utcOffsetMinutes;
  /// The shop's bring-a-friend offer in IQD; 0 when it isn't running one.
  /// Carried here so a booking card can offer the discount without fetching
  /// the whole shop again.
  final int referralDiscount;

  const ReservationShop({
    required this.id,
    required this.name,
    required this.address,
    required this.imageUrl,
    required this.utcOffsetMinutes,
    this.referralDiscount = 0,
  });

  factory ReservationShop.fromJson(Map<String, dynamic> json) => ReservationShop(
        id: json['id'] as String,
        name: json['name'] as String,
        address: json['address'] as String,
        imageUrl: json['imageUrl'] as String?,
        utcOffsetMinutes: json['utcOffsetMinutes'] as int,
        referralDiscount: json['referralDiscount'] as int? ?? 0,
      );
}

class Reservation {
  final String id;
  final String status; // CONFIRMED | COMPLETED | CANCELLED
  final DateTime startsAt;
  final DateTime endsAt;
  final ReservationShop shop;
  final Service service;
  final Barber? barber;
  /// Bring-a-friend discount actually earned on this booking, in IQD. 0 until
  /// both friends have scanned the barber's QR at the shop.
  final int discountAmount;
  /// What is actually due at the chair: the service price minus [discountAmount].
  /// Sent by the server rather than derived here, so the app and the barber's
  /// screen can never disagree about the amount.
  final int payableAmount;
  /// True when this is one cut of a "book for two" double booking.
  final bool isDouble;
  /// Shared by the two cuts of a double, so the app can collapse them into one
  /// card. Null on an ordinary single booking.
  final String? groupId;
  /// On a double, the friend's name (on the friend's cut); null otherwise.
  final String? guestName;

  bool get hasDiscount => discountAmount > 0;

  const Reservation({
    required this.id,
    required this.status,
    required this.startsAt,
    required this.endsAt,
    required this.shop,
    required this.service,
    required this.barber,
    this.discountAmount = 0,
    required this.payableAmount,
    this.isDouble = false,
    this.groupId,
    this.guestName,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) => Reservation(
        id: json['id'] as String,
        status: json['status'] as String,
        startsAt: DateTime.parse(json['startsAt'] as String),
        endsAt: DateTime.parse(json['endsAt'] as String),
        discountAmount: json['discountAmount'] as int? ?? 0,
        isDouble: json['isDouble'] as bool? ?? false,
        groupId: json['groupId'] as String?,
        guestName: json['guestName'] as String?,
        payableAmount: json['payableAmount'] as int? ??
            (json['service'] as Map<String, dynamic>)['price'] as int,
        shop: ReservationShop.fromJson(json['shop'] as Map<String, dynamic>),
        service: Service.fromJson(json['service'] as Map<String, dynamic>),
        barber: json['barber'] == null
            ? null
            : Barber.fromJson(json['barber'] as Map<String, dynamic>),
      );
}

class BarberProfile {
  final String id;
  final String name;
  final String shopName;
  final bool autoApprove;
  /// The shop's bring-a-friend offer in IQD; 0 hides the check-in QR.
  final int referralDiscount;

  const BarberProfile({
    required this.id,
    required this.name,
    required this.shopName,
    this.autoApprove = false,
    this.referralDiscount = 0,
  });

  factory BarberProfile.fromJson(Map<String, dynamic> json) => BarberProfile(
        id: json['id'] as String,
        name: json['name'] as String,
        shopName: (json['shop'] as Map<String, dynamic>)['name'] as String,
        autoApprove: json['autoApprove'] as bool? ?? false,
        referralDiscount: json['referralDiscount'] as int? ?? 0,
      );
}

class TodayAppointment {
  final String id;
  final String serviceName;
  final int durationMin;
  final String customerName;
  final int price;
  final DateTime startsAt;
  final int utcOffsetMinutes;
  final bool done;
  /// One cut of a discounted "book for two" double.
  final bool isDouble;

  const TodayAppointment({
    required this.id,
    required this.serviceName,
    required this.durationMin,
    required this.customerName,
    required this.price,
    required this.startsAt,
    required this.utcOffsetMinutes,
    required this.done,
    this.isDouble = false,
  });

  factory TodayAppointment.fromJson(Map<String, dynamic> json, int utcOffsetMinutes) =>
      TodayAppointment(
        id: json['id'] as String,
        serviceName: json['serviceName'] as String,
        durationMin: json['durationMin'] as int,
        customerName: json['customerName'] as String,
        price: json['price'] as int,
        startsAt: DateTime.parse(json['startsAt'] as String),
        utcOffsetMinutes: utcOffsetMinutes,
        done: json['done'] as bool? ?? false,
        isDouble: json['isDouble'] as bool? ?? false,
      );
}

class BarberStats {
  final BarberProfile profile;
  final int totalCuts;
  final int totalEarnings;
  final int todayBookings;
  final int upcomingBookings;
  final List<BarberRecentCut> recent;

  const BarberStats({
    required this.profile,
    required this.totalCuts,
    required this.totalEarnings,
    required this.todayBookings,
    required this.upcomingBookings,
    required this.recent,
  });

  factory BarberStats.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] as Map<String, dynamic>;
    return BarberStats(
      profile: BarberProfile.fromJson(json['barber'] as Map<String, dynamic>),
      totalCuts: stats['totalCuts'] as int,
      totalEarnings: stats['totalEarnings'] as int,
      todayBookings: stats['todayBookings'] as int,
      upcomingBookings: stats['upcomingBookings'] as int,
      recent: ((json['recent'] as List?) ?? const [])
          .map((r) => BarberRecentCut.fromJson(r as Map<String, dynamic>))
          .toList(),
    );
  }
}

class BarberRequest {
  final String id;
  final String serviceName;
  final int durationMin;
  final String customerName;
  final int price;
  final DateTime startsAt;
  final int utcOffsetMinutes;
  /// One cut of a discounted "book for two" double.
  final bool isDouble;

  const BarberRequest({
    required this.id,
    required this.serviceName,
    required this.durationMin,
    required this.customerName,
    required this.price,
    required this.startsAt,
    required this.utcOffsetMinutes,
    this.isDouble = false,
  });

  factory BarberRequest.fromJson(Map<String, dynamic> json) => BarberRequest(
        id: json['id'] as String,
        isDouble: json['isDouble'] as bool? ?? false,
        serviceName: json['serviceName'] as String,
        durationMin: json['durationMin'] as int,
        customerName: json['customerName'] as String,
        price: json['price'] as int,
        startsAt: DateTime.parse(json['startsAt'] as String),
        utcOffsetMinutes: json['utcOffsetMinutes'] as int,
      );
}

class BarberCustomer {
  final String name;
  final String email;
  final int visits;
  final int spent;
  final DateTime lastVisit;

  const BarberCustomer({
    required this.name,
    required this.email,
    required this.visits,
    required this.spent,
    required this.lastVisit,
  });

  factory BarberCustomer.fromJson(Map<String, dynamic> json) => BarberCustomer(
        name: json['name'] as String,
        email: json['email'] as String,
        visits: json['visits'] as int,
        spent: json['spent'] as int,
        lastVisit: DateTime.parse(json['lastVisit'] as String),
      );
}

class AppNotification {
  final String id;
  final String type; // BOOKING_ACCEPTED | BOOKING_DECLINED
  final String title;
  final String body;
  final bool read;
  final DateTime createdAt;

  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.read,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: json['id'] as String,
        type: json['type'] as String,
        title: json['title'] as String,
        body: json['body'] as String,
        read: json['read'] as bool,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class BarberRecentCut {
  final String id;
  final String serviceName;
  final String customerName;
  final int price;
  final DateTime startsAt;
  final String status;

  const BarberRecentCut({
    required this.id,
    required this.serviceName,
    required this.customerName,
    required this.price,
    required this.startsAt,
    required this.status,
  });

  factory BarberRecentCut.fromJson(Map<String, dynamic> json) => BarberRecentCut(
        id: json['id'] as String,
        serviceName: json['serviceName'] as String,
        customerName: json['customerName'] as String,
        price: json['price'] as int,
        startsAt: DateTime.parse(json['startsAt'] as String),
        status: json['status'] as String,
      );
}

class UserProfile {
  final String id;
  final String email;
  final String? name;
  // True once the user has set their display name on the first-login name
  // screen. The name is chosen exactly once and then locked — there is no
  // rename. While false, the app routes the user to the name screen.
  final bool nameChosen;

  const UserProfile({
    required this.id,
    required this.email,
    this.name,
    this.nameChosen = false,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['id'] as String,
        email: json['email'] as String,
        name: json['name'] as String?,
        nameChosen: json['nameChosen'] as bool? ?? false,
      );
}

/// The caller's side of a bring-a-friend pair.
///

