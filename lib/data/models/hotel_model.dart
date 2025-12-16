class Hotel {
  final String id;
  final String name;
  final String description;
  final String address;
  final String city;
  final String country;
  final double latitude;
  final double longitude;
  final List<String> images;
  final double rating;
  final int reviewCount;
  final double pricePerNight;
  final double? originalPrice;
  final List<String> amenities;
  final List<RoomType> roomTypes;
  final bool isFeatured;
  final bool hasFreeCancellation;
  final bool hasBreakfast;
  final String? specialOffer;
  final int availableRooms;
  final HotelCategory category;

  const Hotel({
    required this.id,
    required this.name,
    required this.description,
    required this.address,
    required this.city,
    required this.country,
    this.latitude = 0,
    this.longitude = 0,
    required this.images,
    required this.rating,
    required this.reviewCount,
    required this.pricePerNight,
    this.originalPrice,
    required this.amenities,
    required this.roomTypes,
    this.isFeatured = false,
    this.hasFreeCancellation = false,
    this.hasBreakfast = false,
    this.specialOffer,
    required this.availableRooms,
    this.category = HotelCategory.hotel,
  });

  bool get hasDiscount =>
      originalPrice != null && originalPrice! > pricePerNight;

  int get discountPercentage {
    if (!hasDiscount) return 0;
    return (((originalPrice! - pricePerNight) / originalPrice!) * 100).round();
  }

  String get formattedPrice => '${pricePerNight.toStringAsFixed(0)} TND';

  String get locationString => '$city, $country';

  String get mainImage => images.isNotEmpty
      ? images.first
      : 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800';

  Hotel copyWith({
    String? id,
    String? name,
    String? description,
    String? address,
    String? city,
    String? country,
    double? latitude,
    double? longitude,
    List<String>? images,
    double? rating,
    int? reviewCount,
    double? pricePerNight,
    double? originalPrice,
    List<String>? amenities,
    List<RoomType>? roomTypes,
    bool? isFeatured,
    bool? hasFreeCancellation,
    bool? hasBreakfast,
    String? specialOffer,
    int? availableRooms,
    HotelCategory? category,
  }) {
    return Hotel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      address: address ?? this.address,
      city: city ?? this.city,
      country: country ?? this.country,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      images: images ?? this.images,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      pricePerNight: pricePerNight ?? this.pricePerNight,
      originalPrice: originalPrice ?? this.originalPrice,
      amenities: amenities ?? this.amenities,
      roomTypes: roomTypes ?? this.roomTypes,
      isFeatured: isFeatured ?? this.isFeatured,
      hasFreeCancellation: hasFreeCancellation ?? this.hasFreeCancellation,
      hasBreakfast: hasBreakfast ?? this.hasBreakfast,
      specialOffer: specialOffer ?? this.specialOffer,
      availableRooms: availableRooms ?? this.availableRooms,
      category: category ?? this.category,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'address': address,
      'city': city,
      'country': country,
      'latitude': latitude,
      'longitude': longitude,
      'images': images,
      'rating': rating,
      'reviewCount': reviewCount,
      'pricePerNight': pricePerNight,
      'originalPrice': originalPrice,
      'amenities': amenities,
      'roomTypes': roomTypes.map((r) => r.toJson()).toList(),
      'isFeatured': isFeatured,
      'hasFreeCancellation': hasFreeCancellation,
      'hasBreakfast': hasBreakfast,
      'specialOffer': specialOffer,
      'availableRooms': availableRooms,
      'category': category.name,
    };
  }

  factory Hotel.fromJson(Map<String, dynamic> json) {
    return Hotel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      address: json['address'] as String,
      city: json['city'] as String,
      country: json['country'] as String,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      images: List<String>.from(json['images'] as List),
      rating: (json['rating'] as num).toDouble(),
      reviewCount: json['reviewCount'] as int,
      pricePerNight: (json['pricePerNight'] as num).toDouble(),
      originalPrice: (json['originalPrice'] as num?)?.toDouble(),
      amenities: List<String>.from(json['amenities'] as List),
      roomTypes: (json['roomTypes'] as List)
          .map((r) => RoomType.fromJson(r as Map<String, dynamic>))
          .toList(),
      isFeatured: json['isFeatured'] as bool? ?? false,
      hasFreeCancellation: json['hasFreeCancellation'] as bool? ?? false,
      hasBreakfast: json['hasBreakfast'] as bool? ?? false,
      specialOffer: json['specialOffer'] as String?,
      availableRooms: json['availableRooms'] as int,
      category: HotelCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => HotelCategory.hotel,
      ),
    );
  }
}

class RoomType {
  final String id;
  final String name;
  final String description;
  final double pricePerNight;
  final int maxGuests;
  final int bedCount;
  final String bedType;
  final double roomSize;
  final List<String> amenities;
  final List<String> images;
  final int availableRooms;

  const RoomType({
    required this.id,
    required this.name,
    required this.description,
    required this.pricePerNight,
    required this.maxGuests,
    required this.bedCount,
    required this.bedType,
    required this.roomSize,
    required this.amenities,
    required this.images,
    required this.availableRooms,
  });

  String get formattedPrice => '\$${pricePerNight.toStringAsFixed(0)}';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'pricePerNight': pricePerNight,
      'maxGuests': maxGuests,
      'bedCount': bedCount,
      'bedType': bedType,
      'roomSize': roomSize,
      'amenities': amenities,
      'images': images,
      'availableRooms': availableRooms,
    };
  }

  factory RoomType.fromJson(Map<String, dynamic> json) {
    return RoomType(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      pricePerNight: (json['pricePerNight'] as num).toDouble(),
      maxGuests: json['maxGuests'] as int,
      bedCount: json['bedCount'] as int,
      bedType: json['bedType'] as String,
      roomSize: (json['roomSize'] as num).toDouble(),
      amenities: List<String>.from(json['amenities'] as List),
      images: List<String>.from(json['images'] as List),
      availableRooms: json['availableRooms'] as int,
    );
  }
}

enum HotelCategory { hotel, resort, villa, apartment, boutique, hostel }

extension HotelCategoryExtension on HotelCategory {
  String get displayName {
    switch (this) {
      case HotelCategory.hotel:
        return 'Hotel';
      case HotelCategory.resort:
        return 'Resort';
      case HotelCategory.villa:
        return 'Villa';
      case HotelCategory.apartment:
        return 'Apartment';
      case HotelCategory.boutique:
        return 'Boutique';
      case HotelCategory.hostel:
        return 'Hostel';
    }
  }

  String get icon {
    switch (this) {
      case HotelCategory.hotel:
        return '🏨';
      case HotelCategory.resort:
        return '🏖️';
      case HotelCategory.villa:
        return '🏡';
      case HotelCategory.apartment:
        return '🏢';
      case HotelCategory.boutique:
        return '✨';
      case HotelCategory.hostel:
        return '🛏️';
    }
  }
}
