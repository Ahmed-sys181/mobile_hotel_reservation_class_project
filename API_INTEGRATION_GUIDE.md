# Hotel Booking App - API Integration Guide

This document outlines how to integrate real APIs into the hotel booking app. Currently, the app uses mock data for demonstration.

## Service Layer Structure

Each service in `lib/services/` is designed to be easily replaceable with real API calls. Here's how to integrate APIs:

---

## 1. Authentication Service

### Current Implementation
**File**: `lib/services/auth_service.dart`

Mock data structure:
```dart
Future<bool> login(String email, String password) async
Future<bool> register(String name, String email, String password, String phone) async
Future<bool> updateProfile(String name, String phone) async
void logout()
```

### API Integration Example
```dart
import 'package:http/http.dart' as http;
import 'dart:convert';

class AuthService {
  final String _baseUrl = 'https://api.example.com/auth';
  String? _token;

  Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _token = data['token'];
        _currentUser = User.fromJson(data['user']);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Similar implementation for register and updateProfile
}
```

### Recommended Services
- Firebase Authentication
- Auth0
- Custom REST API
- JWT-based authentication

### Storage
- Flutter Secure Storage for tokens
- SharedPreferences for user data

---

## 2. Hotel Service

### Current Implementation
**File**: `lib/services/hotel_service.dart`

Methods:
```dart
Future<List<Hotel>> getHotels()
Future<List<Hotel>> searchHotels(String query)
Future<Hotel?> getHotelById(String id)
Future<List<Hotel>> getHotelsByCity(String city)
```

### API Integration Example
```dart
class HotelService {
  final String _baseUrl = 'https://api.example.com/hotels';
  final String _token; // from auth service

  Future<List<Hotel>> getHotels() async {
    try {
      final response = await http.get(
        Uri.parse(_baseUrl),
        headers: {
          'Authorization': 'Bearer $_token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((hotel) => Hotel.fromJson(hotel)).toList();
      }
      throw Exception('Failed to load hotels');
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Hotel>> searchHotels(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/search?q=$query'),
        headers: {'Authorization': 'Bearer $_token'},
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((hotel) => Hotel.fromJson(hotel)).toList();
      }
      throw Exception('Search failed');
    } catch (e) {
      rethrow;
    }
  }
}
```

### API Requirements
- List all hotels: `GET /hotels`
- Search hotels: `GET /hotels/search?q={query}`
- Get hotel details: `GET /hotels/{id}`
- Get hotels by city: `GET /hotels?city={city}`

### Response Format
```json
{
  "id": "1",
  "name": "Hotel Name",
  "location": "Address",
  "city": "City",
  "latitude": 40.7128,
  "longitude": -74.0060,
  "rating": 4.8,
  "reviews": 2450,
  "pricePerNight": 250.0,
  "images": ["url1", "url2"],
  "amenities": ["WiFi", "Pool"],
  "description": "Description",
  "availableRooms": 12
}
```

---

## 3. Booking Service

### Current Implementation
**File**: `lib/services/booking_service.dart`

Methods:
```dart
Future<bool> createBooking(Booking booking)
Future<List<Booking>> getUserBookings(String userId)
Future<Booking?> getBookingById(String bookingId)
Future<bool> cancelBooking(String bookingId)
```

### API Integration Example
```dart
class BookingService {
  final String _baseUrl = 'https://api.example.com/bookings';
  final String _token;

  Future<bool> createBooking(Booking booking) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Authorization': 'Bearer $_token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(booking.toJson()),
      );

      return response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  Future<List<Booking>> getUserBookings(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/user/$userId'),
        headers: {'Authorization': 'Bearer $_token'},
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((booking) => Booking.fromJson(booking)).toList();
      }
      throw Exception('Failed to load bookings');
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> cancelBooking(String bookingId) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/$bookingId/cancel'),
        headers: {'Authorization': 'Bearer $_token'},
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
```

### API Endpoints
- Create booking: `POST /bookings`
- Get user bookings: `GET /bookings/user/{userId}`
- Get booking details: `GET /bookings/{bookingId}`
- Cancel booking: `PUT /bookings/{bookingId}/cancel`

---

## 4. Weather Service

### Current Implementation
**File**: `lib/services/weather_service.dart`

Methods:
```dart
Future<Weather> getWeatherByCity(String city)
```

### API Integration Example
```dart
class WeatherService {
  final String _apiKey = 'your_openweathermap_key';
  final String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  Future<Weather> getWeatherByCity(String city) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$_baseUrl/weather?q=$city&appid=$_apiKey&units=metric'
        ),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Weather(
          condition: data['weather'][0]['main'],
          temperature: (data['main']['temp'] as num).toDouble(),
          feelsLike: (data['main']['feels_like'] as num).toDouble(),
          humidity: data['main']['humidity'],
          windSpeed: (data['wind']['speed'] as num).toDouble(),
          iconCode: data['weather'][0]['icon'],
        );
      }
      throw Exception('Failed to load weather');
    } catch (e) {
      rethrow;
    }
  }
}
```

### Recommended Services
- OpenWeatherMap API
- WeatherAPI
- Weather.gov API
- Custom weather service

### Data Structure
```json
{
  "condition": "Cloudy",
  "temperature": 22.0,
  "feelsLike": 20.5,
  "humidity": 65,
  "windSpeed": 12.5,
  "iconCode": "02d"
}
```

---

## 5. Transport Service

### Current Implementation
**File**: `lib/services/transport_service.dart`

Methods:
```dart
Future<List<Transport>> getTransportByCity(String city)
```

### API Integration Example
```dart
class TransportService {
  final String _baseUrl = 'https://api.example.com/transport';
  final String _token;

  Future<List<Transport>> getTransportByCity(String city) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl?city=$city'),
        headers: {'Authorization': 'Bearer $_token'},
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((t) => Transport.fromJson(t)).toList();
      }
      throw Exception('Failed to load transport');
    } catch (e) {
      rethrow;
    }
  }
}
```

### API Endpoint
- Get transport by city: `GET /transport?city={city}`

### Data Structure
```json
{
  "id": "1",
  "name": "MTA Subway",
  "type": "metro",
  "description": "24/7 underground metro service",
  "price": "$2.75 per ride",
  "icon": "🚇"
}
```

---

## 6. Activity Service

### Current Implementation
**File**: `lib/services/activity_service.dart`

Methods:
```dart
Future<List<Activity>> getActivitiesByCity(String city)
Future<List<Activity>> getActivitiesByCategory(String city, String category)
```

### API Integration Example
```dart
class ActivityService {
  final String _baseUrl = 'https://api.example.com/activities';
  final String _token;

  Future<List<Activity>> getActivitiesByCity(String city) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl?city=$city'),
        headers: {'Authorization': 'Bearer $_token'},
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((a) => Activity.fromJson(a)).toList();
      }
      throw Exception('Failed to load activities');
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Activity>> getActivitiesByCategory(
    String city,
    String category,
  ) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl?city=$city&category=$category'),
        headers: {'Authorization': 'Bearer $_token'},
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((a) => Activity.fromJson(a)).toList();
      }
      throw Exception('Failed to load activities');
    } catch (e) {
      rethrow;
    }
  }
}
```

### API Endpoints
- Get activities by city: `GET /activities?city={city}`
- Get activities by category: `GET /activities?city={city}&category={category}`

### Data Structure
```json
{
  "id": "1",
  "name": "Statue of Liberty Tour",
  "description": "Visit the iconic Statue of Liberty",
  "category": "cultural",
  "image": "https://...",
  "rating": 4.8,
  "price": "$24"
}
```

---

## Error Handling Best Practices

### Add to services:
```dart
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

// In services:
try {
  final response = await http.get(...);
  
  if (response.statusCode == 401) {
    throw ApiException('Unauthorized', statusCode: 401);
  }
  if (response.statusCode == 404) {
    throw ApiException('Not found', statusCode: 404);
  }
  if (response.statusCode != 200) {
    throw ApiException('Server error', statusCode: response.statusCode);
  }
  
  // Process response
} on SocketException {
  throw ApiException('No internet connection');
} on TimeoutException {
  throw ApiException('Request timeout');
} catch (e) {
  throw ApiException('Unexpected error: $e');
}
```

---

## Caching Strategy

### Add caching for performance:
```dart
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

class HotelService {
  final _cacheManager = DefaultCacheManager();

  Future<List<Hotel>> getHotels() async {
    // Try cache first
    try {
      final cachedFile = await _cacheManager.getSingleFile('hotels_list');
      final data = jsonDecode(cachedFile.readAsStringSync());
      // Return cached data
    } catch (e) {
      // Cache miss, fetch from API
    }
  }
}
```

---

## Testing Integration Points

### Add unit tests for API calls:
```dart
void main() {
  group('AuthService', () {
    test('login returns true on success', () async {
      final service = AuthService();
      // Mock http calls
      final result = await service.login('test@example.com', 'password');
      expect(result, true);
    });
  });
}
```

---

## Migration Steps

1. **Create API wrapper classes** using `http` package
2. **Update service files** to call APIs instead of returning mock data
3. **Add error handling** for network failures
4. **Implement caching** for better performance
5. **Add request/response logging** for debugging
6. **Add retry logic** for failed requests
7. **Test thoroughly** with real APIs
8. **Monitor performance** and optimize as needed

---

## Environment Configuration

### Add environment-specific APIs:
```dart
// lib/config/api_config.dart

class ApiConfig {
  static const String devApiUrl = 'https://dev-api.example.com';
  static const String prodApiUrl = 'https://api.example.com';
  
  static String getApiUrl() {
    const String env = String.fromEnvironment('APP_ENV', defaultValue: 'dev');
    return env == 'prod' ? prodApiUrl : devApiUrl;
  }
}

// Run with: flutter run --dart-define=APP_ENV=prod
```

---

## Conclusion

The app is designed with clean architecture principles, making API integration straightforward. Simply replace the mock data implementations in the service layer with real HTTP calls using the same method signatures and return types.
