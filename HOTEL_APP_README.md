# Hotel Booking App

A professional, beautifully architected Flutter hotel booking application with authentication, hotel listings, bookings, and city information.

## Features

### 🔐 Authentication
- **User Registration**: Create new account with name, email, phone, and password
- **User Login**: Secure login with email and password
- **User Accounts**: Manage user profiles with name, email, and phone
- **Profile Management**: Edit and update user information

### 🏨 Hotel Management
- **Hotel Listing**: Browse all available hotels with image previews
- **Search & Filter**: Search hotels by name or city
- **Hotel Details**: View comprehensive hotel information including:
  - Multiple hotel images (carousel)
  - Rating and reviews
  - Description and amenities
  - Available rooms count
  - Price per night

### 📅 Booking System
- **Date Selection**: Choose check-in and check-out dates
- **Room Selection**: Select number of rooms
- **Price Calculation**: Real-time total price calculation
- **Booking Confirmation**: Review and confirm booking details
- **Booking History**: View all past and current bookings
- **Cancel Bookings**: Cancel confirmed bookings

### 🌤️ Weather Information
- **Real-time Weather**: Current weather conditions at hotel location
- **Temperature Display**: Current and feels-like temperature
- **Weather Emoji**: Visual weather indicators
- **Humidity & Wind**: Additional weather metrics

### 🚗 Transportation
- **Multiple Transport Options**: Bus, taxi, metro, bike sharing
- **Transport Details**: Description and pricing for each option
- **City-specific**: Available transport options for each city

### 🎯 Recommended Activities
- **Activity Listings**: Things to do in each hotel's city
- **Categories**: Cultural, adventure, food, shopping, etc.
- **Activity Details**: Description, rating, and pricing
- **City Guides**: Personalized recommendations per city

## Architecture

### Project Structure
```
lib/
├── models/          # Data models (User, Hotel, Booking, etc.)
├── services/        # Business logic (Auth, Hotel, Weather, etc.)
├── providers/       # State management (Provider package)
├── screens/         # UI screens
├── widgets/         # Reusable UI components
├── utils/           # Themes, helpers, constants
└── main.dart        # App entry point
```

### State Management
- **Provider**: Used for reactive state management
- **AuthProvider**: Manages authentication state
- **HotelProvider**: Manages hotel listings and details
- **BookingProvider**: Manages user bookings
- **CityProvider**: Manages city data (weather, transport, activities)

### Design Patterns
- **MVVM Architecture**: Separation of concerns
- **Service Layer**: Abstraction of business logic
- **Repository Pattern**: Data access abstraction
- **Provider Pattern**: Dependency injection and state management

## Technology Stack

- **Framework**: Flutter 3.10+
- **State Management**: Provider 6.0
- **Date Handling**: Intl
- **HTTP**: http (for future API integration)
- **Design**: Material Design 3

## Getting Started

### Prerequisites
- Flutter SDK 3.10 or higher
- Dart 3.0 or higher

### Installation
```bash
# Clone or extract the project
cd class_app

# Get dependencies
flutter pub get

# Run the app
flutter run
```

### Test Credentials
You can use any email/password to create an account. The app uses mock data for demo purposes.

Example:
- Email: test@example.com
- Password: password123
- Name: John Doe
- Phone: +1 (555) 123-4567

## Key Screens

1. **Login Screen** - User authentication
2. **Register Screen** - New account creation
3. **Home Screen** - Hotel browsing and search
4. **Hotel Details Screen** - Detailed hotel information with booking options
5. **Booking Confirmation Screen** - Review and confirm booking
6. **Booking History Screen** - View user's booking history
7. **Profile Screen** - Manage user account

## Features Highlights

### Perfect UI/UX
- Clean, modern Material Design 3 interface
- Smooth animations and transitions
- Intuitive navigation
- Responsive layout
- Professional color scheme

### Perfect Architecture
- Clean code with proper separation of concerns
- Scalable and maintainable structure
- Type-safe data models
- Proper error handling
- Comprehensive state management

### Data Models
- **User**: Authentication and profile info
- **Hotel**: Complete hotel information
- **Booking**: Reservation details and history
- **Weather**: Location weather data
- **Transport**: Transportation options
- **Activity**: Recommended activities

## Mock Data

The app comes with realistic mock data:
- 5 hotels across different cities
- Weather data for each city
- Transport options for each city
- Activities and attractions per city
- Sample user bookings

## Future Enhancements

- Integration with real APIs
- Payment gateway integration
- Push notifications for bookings
- Wishlist/favorites feature
- User reviews and ratings
- Photo upload for profile
- Multi-language support
- Dark mode
- Real-time hotel availability
- Map integration for locations

## Note

This is a demo application using mock data. For production use:
1. Connect to real backend APIs
2. Implement proper authentication (Firebase, JWT, etc.)
3. Add payment processing
4. Implement proper error handling and logging
5. Add analytics and crash reporting
6. Optimize performance and add caching
7. Add comprehensive testing

## License

This project is provided as-is for educational and development purposes.
