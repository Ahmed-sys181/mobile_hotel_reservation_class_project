# 🚀 Quick Start Guide - Hotel Booking App

## Prerequisites
- Flutter SDK 3.10 or higher
- Dart 3.0 or higher
- An emulator or physical device

## Installation & Running

### 1. Get Dependencies
```bash
cd c:\vueJs\flutterProjects\class_app
flutter pub get
```

### 2. Run the App
```bash
flutter run
```

Or with specific device:
```bash
flutter run -d <device_id>
```

## Demo Walkthrough

### Step 1: Register Account
1. App opens with Login Screen
2. Click "Sign Up" link
3. Enter:
   - Name: Your Name
   - Email: test@example.com
   - Phone: +1 (555) 123-4567
   - Password: any password
4. Click "Create Account"

### Step 2: Browse Hotels
1. Home Screen shows list of hotels
2. Scroll through available hotels
3. See hotel name, location, rating, price
4. Search feature at top filters by name/city

### Step 3: Search Hotels
1. Type in search bar
2. Results filter in real-time
3. Clear search to see all hotels again

### Step 4: View Hotel Details
1. Tap on any hotel card
2. See full hotel information:
   - Multiple images (swipe to view)
   - Description
   - Amenities (WiFi, Pool, etc.)
   - Available rooms count
   - Rating and reviews

### Step 5: Book a Hotel
1. On Hotel Details screen:
2. Click "Check-in" date field → Select date
3. Click "Check-out" date field → Select date
4. Use +/- buttons to select number of rooms
5. See total price calculated
6. Scroll down to see:
   - Weather at destination
   - Things to do (activities)
   - Transportation options
7. Click "Continue to Booking"

### Step 6: Confirm Booking
1. Review booking details:
   - Hotel information
   - Check-in and check-out dates
   - Number of nights
   - Number of rooms
   - Price breakdown
2. Click "Confirm Booking"
3. See success message
4. Redirected to Booking History

### Step 7: View Booking History
1. See list of all your bookings
2. Each booking shows:
   - Hotel name
   - Booking ID
   - Status (confirmed, pending, etc.)
   - Dates and nights
   - Total price
3. Can cancel confirmed bookings

### Step 8: Manage Profile
1. Click person icon (top right of Home Screen)
2. View your profile information:
   - Profile picture
   - Name, email, phone
3. Click "Edit Profile" to modify details
4. Click "Logout" to exit account

## Features Summary

| Feature | Location |
|---------|----------|
| Register/Login | Login Screen |
| Browse Hotels | Home Screen |
| Search | Home Screen Search Bar |
| View Details | Hotel Details Screen |
| Date Picker | Hotel Details Screen |
| Weather | Hotel Details Screen |
| Activities | Hotel Details Screen |
| Transport | Hotel Details Screen |
| Book Hotel | Hotel Details + Confirmation |
| View Bookings | Booking History (Tap Any Hotel) |
| Cancel Booking | Booking History Screen |
| Edit Profile | Profile Screen |
| Logout | Profile Screen |

## Test Data Included

### Hotels Available
- **Luxury Palace Hotel** - New York - $250/night
- **Modern City Hotel** - New York - $180/night
- **Beachfront Resort** - Miami - $220/night
- **Downtown Boutique** - San Francisco - $200/night
- **Mountain View Lodge** - Denver - $160/night

### Test Credentials
You can use any email/password combination:
- Email: test@example.com
- Password: password123
- Or create your own during registration

## Navigation Map

```
Login Screen
    ↓
Register Screen (if new user)
    ↓
Home Screen (Hotel Listing & Search)
    ├→ Profile Screen (person icon)
    │  ├→ Edit Profile
    │  └→ Logout
    ↓
Hotel Details Screen (tap hotel)
    ├→ Date Selection
    ├→ Room Selection
    ├→ Weather View
    ├→ Activities View
    ├→ Transport View
    ↓
Booking Confirmation Screen
    ├→ Review Details
    ├→ Confirm Booking
    ├→ Cancel
    ↓
Booking History Screen
    ├→ View All Bookings
    ├→ Cancel Bookings
    └→ Back to Home
```

## Common Actions

### Search for Hotels
1. Go to Home Screen
2. Tap search bar
3. Type hotel name or city name
4. Results filter automatically
5. Clear to see all

### Change Check-in/Check-out Dates
1. Go to Hotel Details
2. Tap date fields
3. Calendar picker opens
4. Select dates
5. Price updates automatically

### Adjust Number of Rooms
1. Go to Hotel Details
2. Use +/- buttons in "Number of Rooms" section
3. Maximum limited to available rooms
4. Price updates in real-time

### Cancel a Booking
1. Go to Booking History
2. Find booking to cancel
3. Tap "Cancel" button
4. Confirm in dialog
5. Booking status changes to "cancelled"

### View Transportation Options
1. Go to Hotel Details
2. Scroll to "Transportation" section
3. See all transport options for that city
4. Types include: Bus, Taxi, Metro, Bike

### View Activities
1. Go to Hotel Details
2. Scroll to "Things to Do" section
3. See recommended activities for that city
4. Includes rating and price

## Troubleshooting

### App Won't Start
- Ensure Flutter SDK is installed: `flutter --version`
- Run `flutter clean` then `flutter pub get`
- Check device is connected: `flutter devices`

### Compilation Errors
```bash
flutter clean
flutter pub get
flutter run
```

### Slow Performance
- Close other apps
- Use release build: `flutter run --release`
- Restart emulator/device

### Search Not Working
- Make sure to type in the search field
- Search is case-insensitive
- Try searching by exact city name

### Date Picker Issues
- Ensure check-out date is after check-in
- Check-in minimum is today
- Dates up to 1 year in future allowed

## File Structure Quick Reference

```
lib/
├── main.dart              ← Start here (App entry point)
├── screens/               ← All app screens
├── models/                ← Data structures
├── services/              ← Business logic
├── providers/             ← State management
├── widgets/               ← Reusable components
└── utils/                 ← Themes and helpers
```

## Next Steps

1. **Explore Code**: Open files in `lib/` folder
2. **Customize**: Change colors in `lib/utils/app_theme.dart`
3. **Add Features**: Extend services with new functionality
4. **Connect API**: Follow `API_INTEGRATION_GUIDE.md`
5. **Deploy**: Build APK/IPA for production

## Key Files to Know

| File | Purpose |
|------|---------|
| `main.dart` | App setup and routing |
| `lib/utils/app_theme.dart` | Colors and styling |
| `lib/providers/*` | State management |
| `lib/services/*` | Business logic |
| `lib/screens/*` | UI screens |

## Tips & Tricks

- 📱 Rotate device to see responsive layout
- 🔍 Use search bar to filter hotels quickly
- 📅 Select dates to see price updates
- 💾 Logout and login to test auth flow
- 🎨 Modify theme in `app_theme.dart`
- 🔧 Add print() statements for debugging
- ⚡ Use hot reload during development

## Need Help?

1. Check the `README.md` for detailed documentation
2. Review `APP_IMPLEMENTATION_SUMMARY.md` for architecture
3. See `API_INTEGRATION_GUIDE.md` for backend integration
4. Check individual files for inline code comments

## What to Try First

1. ✅ Register a new account
2. ✅ Search for "Miami"
3. ✅ Click on "Beachfront Resort"
4. ✅ Select dates next week
5. ✅ Confirm booking
6. ✅ View booking history
7. ✅ Go to profile and edit name
8. ✅ Logout and login again

Enjoy exploring the app! 🎉
