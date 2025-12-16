import 'package:uuid/uuid.dart';
import '../models/user_model.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  User? _currentUser;
  final _uuid = const Uuid();

  // Mock user database
  final Map<String, Map<String, dynamic>> _users = {
    'demo@reservy.tn': {
      'password': 'demo123',
      'user': {
        'id': 'user_001',
        'email': 'demo@reservy.tn',
        'name': 'Ahmed Amin Alyeni',
        'phone': '+1 234 567 8900',
        'avatarUrl':
            'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=200',
        'createdAt': '2024-01-15T10:00:00Z',
        'loyaltyPoints': 2500,
        'membershipTier': 'gold',
      },
    },
  };

  User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  Future<AuthResult> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));

    final userRecord = _users[email.toLowerCase()];
    if (userRecord == null) {
      return AuthResult.failure('No account found with this email');
    }

    if (userRecord['password'] != password) {
      return AuthResult.failure('Incorrect password');
    }

    _currentUser = User.fromJson(userRecord['user'] as Map<String, dynamic>);
    return AuthResult.success(_currentUser!);
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    if (_users.containsKey(email.toLowerCase())) {
      return AuthResult.failure('An account with this email already exists');
    }

    final newUser = User(
      id: _uuid.v4(),
      email: email.toLowerCase(),
      name: name,
      phone: phone,
      createdAt: DateTime.now(),
      loyaltyPoints: 100, // Welcome bonus
      membershipTier: 'bronze',
    );

    _users[email.toLowerCase()] = {
      'password': password,
      'user': newUser.toJson(),
    };

    _currentUser = newUser;
    return AuthResult.success(newUser);
  }

  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _currentUser = null;
  }

  Future<AuthResult> updateProfile({
    String? name,
    String? phone,
    String? avatarUrl,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    if (_currentUser == null) {
      return AuthResult.failure('Not authenticated');
    }

    _currentUser = _currentUser!.copyWith(
      name: name ?? _currentUser!.name,
      phone: phone ?? _currentUser!.phone,
      avatarUrl: avatarUrl ?? _currentUser!.avatarUrl,
    );

    // Update in mock database
    final userRecord = _users[_currentUser!.email];
    if (userRecord != null) {
      userRecord['user'] = _currentUser!.toJson();
    }

    return AuthResult.success(_currentUser!);
  }

  Future<AuthResult> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    await Future.delayed(const Duration(milliseconds: 500));

    if (_currentUser == null) {
      return AuthResult.failure('Not authenticated');
    }

    final userRecord = _users[_currentUser!.email];
    if (userRecord == null || userRecord['password'] != currentPassword) {
      return AuthResult.failure('Current password is incorrect');
    }

    userRecord['password'] = newPassword;
    return AuthResult.success(_currentUser!);
  }

  void addLoyaltyPoints(int points) {
    if (_currentUser != null) {
      final newPoints = _currentUser!.loyaltyPoints + points;
      String newTier = _currentUser!.membershipTier;

      if (newPoints >= 10000) {
        newTier = 'platinum';
      } else if (newPoints >= 5000) {
        newTier = 'gold';
      } else if (newPoints >= 2000) {
        newTier = 'silver';
      }

      _currentUser = _currentUser!.copyWith(
        loyaltyPoints: newPoints,
        membershipTier: newTier,
      );

      final userRecord = _users[_currentUser!.email];
      if (userRecord != null) {
        userRecord['user'] = _currentUser!.toJson();
      }
    }
  }
}

class AuthResult {
  final bool isSuccess;
  final User? user;
  final String? errorMessage;

  AuthResult._({required this.isSuccess, this.user, this.errorMessage});

  factory AuthResult.success(User user) {
    return AuthResult._(isSuccess: true, user: user);
  }

  factory AuthResult.failure(String message) {
    return AuthResult._(isSuccess: false, errorMessage: message);
  }
}
