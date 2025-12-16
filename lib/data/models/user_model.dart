class User {
  final String id;
  final String email;
  final String name;
  final String? phone;
  final String? avatarUrl;
  final DateTime createdAt;
  final int loyaltyPoints;
  final String membershipTier; // bronze, silver, gold, platinum

  const User({
    required this.id,
    required this.email,
    required this.name,
    this.phone,
    this.avatarUrl,
    required this.createdAt,
    this.loyaltyPoints = 0,
    this.membershipTier = 'bronze',
  });

  User copyWith({
    String? id,
    String? email,
    String? name,
    String? phone,
    String? avatarUrl,
    DateTime? createdAt,
    int? loyaltyPoints,
    String? membershipTier,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
      membershipTier: membershipTier ?? this.membershipTier,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'phone': phone,
      'avatarUrl': avatarUrl,
      'createdAt': createdAt.toIso8601String(),
      'loyaltyPoints': loyaltyPoints,
      'membershipTier': membershipTier,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      loyaltyPoints: json['loyaltyPoints'] as int? ?? 0,
      membershipTier: json['membershipTier'] as String? ?? 'bronze',
    );
  }

  String get tierIcon {
    switch (membershipTier.toLowerCase()) {
      case 'platinum':
        return '💎';
      case 'gold':
        return '🥇';
      case 'silver':
        return '🥈';
      default:
        return '🥉';
    }
  }

  double get discountPercentage {
    switch (membershipTier.toLowerCase()) {
      case 'platinum':
        return 0.15;
      case 'gold':
        return 0.10;
      case 'silver':
        return 0.05;
      default:
        return 0.0;
    }
  }
}
