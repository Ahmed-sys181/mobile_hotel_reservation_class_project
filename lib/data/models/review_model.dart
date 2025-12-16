class Review {
  final String id;
  final String hotelId;
  final String userId;
  final String userName;
  final String? userAvatar;
  final double rating;
  final String title;
  final String content;
  final List<String> images;
  final DateTime createdAt;
  final int helpfulCount;
  final ReviewCategory category;
  final Map<String, double>? detailedRatings;

  const Review({
    required this.id,
    required this.hotelId,
    required this.userId,
    required this.userName,
    this.userAvatar,
    required this.rating,
    required this.title,
    required this.content,
    this.images = const [],
    required this.createdAt,
    this.helpfulCount = 0,
    this.category = ReviewCategory.couple,
    this.detailedRatings,
  });

  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays > 365) {
      return '${(difference.inDays / 365).floor()} year(s) ago';
    } else if (difference.inDays > 30) {
      return '${(difference.inDays / 30).floor()} month(s) ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} day(s) ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour(s) ago';
    } else {
      return 'Just now';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hotelId': hotelId,
      'userId': userId,
      'userName': userName,
      'userAvatar': userAvatar,
      'rating': rating,
      'title': title,
      'content': content,
      'images': images,
      'createdAt': createdAt.toIso8601String(),
      'helpfulCount': helpfulCount,
      'category': category.name,
      'detailedRatings': detailedRatings,
    };
  }

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] as String,
      hotelId: json['hotelId'] as String,
      userId: json['userId'] as String,
      userName: json['userName'] as String,
      userAvatar: json['userAvatar'] as String?,
      rating: (json['rating'] as num).toDouble(),
      title: json['title'] as String,
      content: json['content'] as String,
      images: List<String>.from(json['images'] as List? ?? []),
      createdAt: DateTime.parse(json['createdAt'] as String),
      helpfulCount: json['helpfulCount'] as int? ?? 0,
      category: ReviewCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => ReviewCategory.couple,
      ),
      detailedRatings: json['detailedRatings'] != null
          ? Map<String, double>.from(json['detailedRatings'] as Map)
          : null,
    );
  }
}

enum ReviewCategory { solo, couple, family, business, friends }

extension ReviewCategoryExtension on ReviewCategory {
  String get displayName {
    switch (this) {
      case ReviewCategory.solo:
        return 'Solo Traveler';
      case ReviewCategory.couple:
        return 'Couple';
      case ReviewCategory.family:
        return 'Family';
      case ReviewCategory.business:
        return 'Business';
      case ReviewCategory.friends:
        return 'Friends';
    }
  }

  String get icon {
    switch (this) {
      case ReviewCategory.solo:
        return '👤';
      case ReviewCategory.couple:
        return '💑';
      case ReviewCategory.family:
        return '👨‍👩‍👧‍👦';
      case ReviewCategory.business:
        return '💼';
      case ReviewCategory.friends:
        return '👥';
    }
  }
}

class HotelRatingSummary {
  final double overall;
  final int totalReviews;
  final double cleanliness;
  final double comfort;
  final double location;
  final double facilities;
  final double staff;
  final double valueForMoney;
  final Map<int, int> ratingDistribution;

  const HotelRatingSummary({
    required this.overall,
    required this.totalReviews,
    required this.cleanliness,
    required this.comfort,
    required this.location,
    required this.facilities,
    required this.staff,
    required this.valueForMoney,
    required this.ratingDistribution,
  });

  factory HotelRatingSummary.fromJson(Map<String, dynamic> json) {
    return HotelRatingSummary(
      overall: (json['overall'] as num).toDouble(),
      totalReviews: json['totalReviews'] as int,
      cleanliness: (json['cleanliness'] as num).toDouble(),
      comfort: (json['comfort'] as num).toDouble(),
      location: (json['location'] as num).toDouble(),
      facilities: (json['facilities'] as num).toDouble(),
      staff: (json['staff'] as num).toDouble(),
      valueForMoney: (json['valueForMoney'] as num).toDouble(),
      ratingDistribution: Map<int, int>.from(json['ratingDistribution'] as Map),
    );
  }

  String get ratingText {
    if (overall >= 4.5) return 'Exceptional';
    if (overall >= 4.0) return 'Excellent';
    if (overall >= 3.5) return 'Very Good';
    if (overall >= 3.0) return 'Good';
    if (overall >= 2.0) return 'Fair';
    return 'Poor';
  }
}
