import '../models/hotel_model.dart';
import '../models/review_model.dart';

class HotelService {
  static final HotelService _instance = HotelService._internal();
  factory HotelService() => _instance;
  HotelService._internal();

  final List<Hotel> _hotels = _generateMockHotels();
  final Set<String> _favoriteIds = {};

  Future<List<Hotel>> getHotels({
    String? searchQuery,
    String? city,
    HotelCategory? category,
    double? minPrice,
    double? maxPrice,
    double? minRating,
    List<String>? amenities,
    SortOption sortBy = SortOption.recommended,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    List<Hotel> filtered = List.from(_hotels);

    // Apply filters
    if (searchQuery != null && searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      filtered = filtered
          .where(
            (h) =>
                h.name.toLowerCase().contains(query) ||
                h.city.toLowerCase().contains(query) ||
                h.country.toLowerCase().contains(query) ||
                h.description.toLowerCase().contains(query),
          )
          .toList();
    }

    if (city != null && city.isNotEmpty) {
      filtered = filtered
          .where((h) => h.city.toLowerCase() == city.toLowerCase())
          .toList();
    }

    if (category != null) {
      filtered = filtered.where((h) => h.category == category).toList();
    }

    if (minPrice != null) {
      filtered = filtered.where((h) => h.pricePerNight >= minPrice).toList();
    }

    if (maxPrice != null) {
      filtered = filtered.where((h) => h.pricePerNight <= maxPrice).toList();
    }

    if (minRating != null) {
      filtered = filtered.where((h) => h.rating >= minRating).toList();
    }

    if (amenities != null && amenities.isNotEmpty) {
      filtered = filtered
          .where((h) => amenities.every((a) => h.amenities.contains(a)))
          .toList();
    }

    // Apply sorting
    switch (sortBy) {
      case SortOption.priceLowest:
        filtered.sort((a, b) => a.pricePerNight.compareTo(b.pricePerNight));
        break;
      case SortOption.priceHighest:
        filtered.sort((a, b) => b.pricePerNight.compareTo(a.pricePerNight));
        break;
      case SortOption.rating:
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case SortOption.popularity:
        filtered.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
        break;
      case SortOption.recommended:
        filtered.sort((a, b) {
          if (a.isFeatured && !b.isFeatured) return -1;
          if (!a.isFeatured && b.isFeatured) return 1;
          return b.rating.compareTo(a.rating);
        });
    }

    return filtered;
  }

  Future<Hotel?> getHotelById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _hotels.firstWhere((h) => h.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<List<Hotel>> getFeaturedHotels() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _hotels.where((h) => h.isFeatured).take(5).toList();
  }

  Future<List<Hotel>> getDealsOfTheDay() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _hotels.where((h) => h.hasDiscount).take(4).toList();
  }

  Future<List<Hotel>> getNearbyHotels(String city) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _hotels
        .where((h) => h.city.toLowerCase() == city.toLowerCase())
        .take(5)
        .toList();
  }

  Future<List<Hotel>> getRecentlyViewed() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _hotels.take(3).toList();
  }

  Future<List<String>> getPopularCities() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return [
      'Paris',
      'Tokyo',
      'New York',
      'Dubai',
      'London',
      'Bali',
      'Maldives',
      'Singapore',
    ];
  }

  Future<List<String>> getAllAmenities() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return [
      'Free WiFi',
      'Pool',
      'Spa',
      'Gym',
      'Restaurant',
      'Bar',
      'Room Service',
      'Parking',
      'Airport Shuttle',
      'Pet Friendly',
      'Beach Access',
      'Golf Course',
      'Tennis Court',
      'Kids Club',
    ];
  }

  // Favorites
  Set<String> get favoriteIds => _favoriteIds;

  Future<void> toggleFavorite(String hotelId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (_favoriteIds.contains(hotelId)) {
      _favoriteIds.remove(hotelId);
    } else {
      _favoriteIds.add(hotelId);
    }
  }

  bool isFavorite(String hotelId) => _favoriteIds.contains(hotelId);

  Future<List<Hotel>> getFavorites() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _hotels.where((h) => _favoriteIds.contains(h.id)).toList();
  }

  // Reviews
  Future<List<Review>> getHotelReviews(String hotelId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _generateMockReviews(hotelId);
  }

  Future<HotelRatingSummary> getHotelRatingSummary(String hotelId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final hotel = await getHotelById(hotelId);
    return HotelRatingSummary(
      overall: hotel?.rating ?? 4.5,
      totalReviews: hotel?.reviewCount ?? 0,
      cleanliness: 4.7,
      comfort: 4.5,
      location: 4.8,
      facilities: 4.4,
      staff: 4.6,
      valueForMoney: 4.3,
      ratingDistribution: {5: 150, 4: 80, 3: 30, 2: 10, 1: 5},
    );
  }
}

enum SortOption { recommended, priceLowest, priceHighest, rating, popularity }

extension SortOptionExtension on SortOption {
  String get displayName {
    switch (this) {
      case SortOption.recommended:
        return 'Recommended';
      case SortOption.priceLowest:
        return 'Price: Low to High';
      case SortOption.priceHighest:
        return 'Price: High to Low';
      case SortOption.rating:
        return 'Highest Rated';
      case SortOption.popularity:
        return 'Most Popular';
    }
  }
}

List<Hotel> _generateMockHotels() {
  return [
    Hotel(
      id: 'hotel_001',
      name: 'The Grand Palace Hotel',
      description:
          'Experience unparalleled luxury at The Grand Palace Hotel, where timeless elegance meets modern sophistication. Nestled in the heart of Paris, our 5-star establishment offers breathtaking views of the Eiffel Tower and world-class amenities.',
      address: '15 Avenue des Champs-Élysées',
      city: 'Paris',
      country: 'France',
      latitude: 48.8566,
      longitude: 2.3522,
      images: [
        'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800',
        'https://images.unsplash.com/photo-1582719508461-905c673771fd?w=800',
        'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800',
      ],
      rating: 4.9,
      reviewCount: 1247,
      pricePerNight: 450,
      originalPrice: 550,
      amenities: [
        'Free WiFi',
        'Pool',
        'Spa',
        'Gym',
        'Restaurant',
        'Bar',
        'Room Service',
        'Parking',
      ],
      roomTypes: _generateRoomTypes(450),
      isFeatured: true,
      hasFreeCancellation: true,
      hasBreakfast: true,
      specialOffer: '20% off for stays over 3 nights',
      availableRooms: 12,
      category: HotelCategory.hotel,
    ),
    Hotel(
      id: 'hotel_002',
      name: 'Sakura Garden Resort',
      description:
          'Immerse yourself in Japanese tranquility at Sakura Garden Resort. Our traditional ryokan-style accommodations blend authentic Japanese culture with modern comfort, featuring private onsen baths and meticulously maintained gardens.',
      address: '2-1-1 Shinjuku',
      city: 'Tokyo',
      country: 'Japan',
      latitude: 35.6762,
      longitude: 139.6503,
      images: [
        'https://images.unsplash.com/photo-1540541338287-41700207dee6?w=800',
        'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800',
        'https://images.unsplash.com/photo-1551882547-ff40c63fe5fa?w=800',
      ],
      rating: 4.8,
      reviewCount: 892,
      pricePerNight: 380,
      amenities: ['Free WiFi', 'Spa', 'Restaurant', 'Room Service', 'Garden'],
      roomTypes: _generateRoomTypes(380),
      isFeatured: true,
      hasFreeCancellation: true,
      hasBreakfast: true,
      availableRooms: 8,
      category: HotelCategory.resort,
    ),
    Hotel(
      id: 'hotel_003',
      name: 'Manhattan Sky Tower',
      description:
          'Rise above the city at Manhattan Sky Tower, where floor-to-ceiling windows offer panoramic views of the New York skyline. Located in the heart of Midtown, experience the energy of NYC with world-class dining and entertainment at your doorstep.',
      address: '350 5th Avenue',
      city: 'New York',
      country: 'USA',
      latitude: 40.7484,
      longitude: -73.9857,
      images: [
        'https://images.unsplash.com/photo-1571003123894-1f0594d2b5d9?w=800',
        'https://images.unsplash.com/photo-1564501049412-61c2a3083791?w=800',
        'https://images.unsplash.com/photo-1560624052-449f5ddf0c31?w=800',
      ],
      rating: 4.7,
      reviewCount: 2156,
      pricePerNight: 520,
      originalPrice: 650,
      amenities: [
        'Free WiFi',
        'Gym',
        'Restaurant',
        'Bar',
        'Room Service',
        'Parking',
        'Spa',
      ],
      roomTypes: _generateRoomTypes(520),
      isFeatured: true,
      hasFreeCancellation: true,
      hasBreakfast: false,
      specialOffer: 'Free breakfast for weekend stays',
      availableRooms: 25,
      category: HotelCategory.hotel,
    ),
    Hotel(
      id: 'hotel_004',
      name: 'Burj Al Arab Suites',
      description:
          'Welcome to the world\'s most luxurious hotel. Burj Al Arab Suites offers an unprecedented level of service and opulence. Each duplex suite features a private butler, chauffeur-driven Rolls Royce, and helipad transfer.',
      address: 'Jumeirah Beach Road',
      city: 'Dubai',
      country: 'UAE',
      latitude: 25.1412,
      longitude: 55.1853,
      images: [
        'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?w=800',
        'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?w=800',
        'https://images.unsplash.com/photo-1445019980597-93fa8acb246c?w=800',
      ],
      rating: 4.9,
      reviewCount: 3421,
      pricePerNight: 1200,
      amenities: [
        'Free WiFi',
        'Pool',
        'Spa',
        'Gym',
        'Restaurant',
        'Bar',
        'Room Service',
        'Beach Access',
        'Airport Shuttle',
      ],
      roomTypes: _generateRoomTypes(1200),
      isFeatured: true,
      hasFreeCancellation: true,
      hasBreakfast: true,
      availableRooms: 5,
      category: HotelCategory.boutique,
    ),
    Hotel(
      id: 'hotel_005',
      name: 'The Savoy London',
      description:
          'A legendary London landmark since 1889, The Savoy combines timeless glamour with contemporary luxury. Located on the Strand, enjoy stunning Thames views and access to world-famous West End theatres.',
      address: 'Strand, London',
      city: 'London',
      country: 'UK',
      latitude: 51.5101,
      longitude: -0.1201,
      images: [
        'https://images.unsplash.com/photo-1596178065887-1198b6148b2b?w=800',
        'https://images.unsplash.com/photo-1568084680786-a84f91d1153c?w=800',
        'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800',
      ],
      rating: 4.8,
      reviewCount: 1876,
      pricePerNight: 480,
      amenities: [
        'Free WiFi',
        'Spa',
        'Gym',
        'Restaurant',
        'Bar',
        'Room Service',
      ],
      roomTypes: _generateRoomTypes(480),
      isFeatured: false,
      hasFreeCancellation: true,
      hasBreakfast: true,
      availableRooms: 15,
      category: HotelCategory.hotel,
    ),
    Hotel(
      id: 'hotel_006',
      name: 'Bali Paradise Villa',
      description:
          'Discover your own private paradise at our exclusive beachfront villas in Bali. Each villa features a private infinity pool, outdoor shower, and direct beach access. Experience authentic Balinese hospitality and cuisine.',
      address: 'Jl. Pantai Kuta',
      city: 'Bali',
      country: 'Indonesia',
      latitude: -8.7185,
      longitude: 115.1686,
      images: [
        'https://images.unsplash.com/photo-1573843981267-be1999ff37cd?w=800',
        'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=800',
        'https://images.unsplash.com/photo-1555400038-63f5ba517a47?w=800',
      ],
      rating: 4.9,
      reviewCount: 654,
      pricePerNight: 350,
      originalPrice: 420,
      amenities: [
        'Free WiFi',
        'Pool',
        'Spa',
        'Restaurant',
        'Beach Access',
        'Room Service',
      ],
      roomTypes: _generateRoomTypes(350),
      isFeatured: true,
      hasFreeCancellation: true,
      hasBreakfast: true,
      specialOffer: 'Complimentary spa treatment',
      availableRooms: 6,
      category: HotelCategory.villa,
    ),
    Hotel(
      id: 'hotel_007',
      name: 'Maldives Overwater Bungalow',
      description:
          'Wake up to crystal-clear waters and endless ocean views in our overwater bungalows. Featuring glass floor panels, private decks with ocean access, and world-class snorkeling right at your doorstep.',
      address: 'North Malé Atoll',
      city: 'Maldives',
      country: 'Maldives',
      latitude: 4.1755,
      longitude: 73.5093,
      images: [
        'https://images.unsplash.com/photo-1514282401047-d79a71a590e8?w=800',
        'https://images.unsplash.com/photo-1439066615861-d1af74d74000?w=800',
        'https://images.unsplash.com/photo-1602002418082-a4443e081dd1?w=800',
      ],
      rating: 5.0,
      reviewCount: 423,
      pricePerNight: 890,
      amenities: [
        'Free WiFi',
        'Pool',
        'Spa',
        'Restaurant',
        'Beach Access',
        'Room Service',
        'Airport Shuttle',
      ],
      roomTypes: _generateRoomTypes(890),
      isFeatured: false,
      hasFreeCancellation: true,
      hasBreakfast: true,
      availableRooms: 4,
      category: HotelCategory.resort,
    ),
    Hotel(
      id: 'hotel_008',
      name: 'Marina Bay Sands',
      description:
          'An iconic Singapore landmark featuring the world\'s largest rooftop infinity pool. Enjoy stunning views of the city skyline, world-class shopping, dining, and entertainment all under one roof.',
      address: '10 Bayfront Avenue',
      city: 'Singapore',
      country: 'Singapore',
      latitude: 1.2834,
      longitude: 103.8607,
      images: [
        'https://images.unsplash.com/photo-1525625293386-3f8f99389edd?w=800',
        'https://images.unsplash.com/photo-1566665797739-1674de7a421a?w=800',
        'https://images.unsplash.com/photo-1549294413-26f195200c16?w=800',
      ],
      rating: 4.7,
      reviewCount: 5432,
      pricePerNight: 550,
      originalPrice: 680,
      amenities: [
        'Free WiFi',
        'Pool',
        'Spa',
        'Gym',
        'Restaurant',
        'Bar',
        'Room Service',
        'Parking',
      ],
      roomTypes: _generateRoomTypes(550),
      isFeatured: false,
      hasFreeCancellation: false,
      hasBreakfast: false,
      specialOffer: '15% off with advance booking',
      availableRooms: 50,
      category: HotelCategory.hotel,
    ),
  ];
}

List<RoomType> _generateRoomTypes(double basePrice) {
  return [
    RoomType(
      id: 'room_standard',
      name: 'Standard Room',
      description:
          'Comfortable room with essential amenities for a pleasant stay.',
      pricePerNight: basePrice,
      maxGuests: 2,
      bedCount: 1,
      bedType: 'Queen Bed',
      roomSize: 28,
      amenities: ['Free WiFi', 'Air Conditioning', 'TV', 'Mini Bar', 'Safe'],
      images: [
        'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800',
      ],
      availableRooms: 10,
    ),
    RoomType(
      id: 'room_deluxe',
      name: 'Deluxe Room',
      description: 'Spacious room with premium amenities and city views.',
      pricePerNight: basePrice * 1.3,
      maxGuests: 2,
      bedCount: 1,
      bedType: 'King Bed',
      roomSize: 38,
      amenities: [
        'Free WiFi',
        'Air Conditioning',
        'TV',
        'Mini Bar',
        'Safe',
        'Bathtub',
        'City View',
      ],
      images: [
        'https://images.unsplash.com/photo-1582719508461-905c673771fd?w=800',
      ],
      availableRooms: 8,
    ),
    RoomType(
      id: 'room_suite',
      name: 'Executive Suite',
      description:
          'Luxurious suite with separate living area and panoramic views.',
      pricePerNight: basePrice * 2,
      maxGuests: 4,
      bedCount: 2,
      bedType: 'King Bed + Sofa Bed',
      roomSize: 65,
      amenities: [
        'Free WiFi',
        'Air Conditioning',
        'TV',
        'Mini Bar',
        'Safe',
        'Bathtub',
        'Panoramic View',
        'Lounge Access',
        'Butler Service',
      ],
      images: [
        'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800',
      ],
      availableRooms: 4,
    ),
  ];
}

List<Review> _generateMockReviews(String hotelId) {
  return [
    Review(
      id: 'review_001',
      hotelId: hotelId,
      userId: 'user_001',
      userName: 'Sarah Johnson',
      userAvatar:
          'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=100',
      rating: 5.0,
      title: 'Absolutely stunning experience!',
      content:
          'From the moment we arrived, we were treated like royalty. The room was immaculate, the views were breathtaking, and the staff went above and beyond to make our anniversary special. The spa was world-class and the restaurant served the most exquisite cuisine. Cannot wait to return!',
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      helpfulCount: 24,
      category: ReviewCategory.couple,
    ),
    Review(
      id: 'review_002',
      hotelId: hotelId,
      userId: 'user_002',
      userName: 'Michael Chen',
      userAvatar:
          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=100',
      rating: 4.5,
      title: 'Great location and amenities',
      content:
          'Perfect for business travel. The location is unbeatable, WiFi was fast and reliable, and the business center had everything I needed. The only minor issue was the slow room service, but the quality of food made up for it.',
      createdAt: DateTime.now().subtract(const Duration(days: 12)),
      helpfulCount: 18,
      category: ReviewCategory.business,
    ),
    Review(
      id: 'review_003',
      hotelId: hotelId,
      userId: 'user_003',
      userName: 'The Martinez Family',
      userAvatar:
          'https://images.unsplash.com/photo-1502685104226-ee32379fefbe?w=100',
      rating: 4.8,
      title: 'Family-friendly paradise',
      content:
          'Our kids had the time of their lives! The kids club was fantastic, the pool area was safe and fun, and the staff were incredibly patient and helpful with our little ones. The family suite was spacious and well-equipped. Highly recommend for families!',
      createdAt: DateTime.now().subtract(const Duration(days: 21)),
      helpfulCount: 32,
      category: ReviewCategory.family,
    ),
  ];
}
