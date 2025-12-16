import 'package:flutter/material.dart';
import '../../data/models/booking_model.dart';
import '../../data/models/hotel_model.dart';
import '../../data/services/booking_service.dart';

class BookingProvider extends ChangeNotifier {
  final BookingService _bookingService = BookingService();

  List<Booking> _bookings = [];
  List<Booking> _upcomingBookings = [];
  List<Booking> _pastBookings = [];
  Booking? _currentBooking;
  BookingPriceBreakdown? _priceBreakdown;

  bool _isLoading = false;
  bool _isCreatingBooking = false;
  String? _errorMessage;
  String? _successMessage;

  // Booking form state
  DateTime? _checkInDate;
  DateTime? _checkOutDate;
  int _numberOfRooms = 1;
  int _numberOfGuests = 2;
  RoomType? _selectedRoomType;
  bool _hasBreakfast = false;
  bool _hasAirportTransfer = false;
  String? _specialRequests;

  // Getters
  List<Booking> get bookings => _bookings;
  List<Booking> get upcomingBookings => _upcomingBookings;
  List<Booking> get pastBookings => _pastBookings;
  Booking? get currentBooking => _currentBooking;
  BookingPriceBreakdown? get priceBreakdown => _priceBreakdown;
  bool get isLoading => _isLoading;
  bool get isCreatingBooking => _isCreatingBooking;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  DateTime? get checkInDate => _checkInDate;
  DateTime? get checkOutDate => _checkOutDate;
  int get numberOfRooms => _numberOfRooms;
  int get numberOfGuests => _numberOfGuests;
  RoomType? get selectedRoomType => _selectedRoomType;
  bool get hasBreakfast => _hasBreakfast;
  bool get hasAirportTransfer => _hasAirportTransfer;
  String? get specialRequests => _specialRequests;

  int get numberOfNights {
    if (_checkInDate == null || _checkOutDate == null) return 0;
    return _checkOutDate!.difference(_checkInDate!).inDays;
  }

  bool get canProceedToBooking =>
      _checkInDate != null &&
      _checkOutDate != null &&
      _selectedRoomType != null &&
      numberOfNights > 0;

  Future<void> loadUserBookings(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _bookings = await _bookingService.getUserBookings(userId);
      _upcomingBookings = await _bookingService.getUpcomingBookings(userId);
      _pastBookings = await _bookingService.getPastBookings(userId);
    } catch (e) {
      _errorMessage = 'Failed to load bookings';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadBookingDetails(String bookingId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentBooking = await _bookingService.getBookingById(bookingId);
    } catch (e) {
      _errorMessage = 'Failed to load booking details';
    }

    _isLoading = false;
    notifyListeners();
  }

  // Booking form methods
  void setCheckInDate(DateTime date) {
    _checkInDate = date;
    // Ensure checkout is after checkin
    if (_checkOutDate != null &&
        _checkOutDate!.isBefore(date.add(const Duration(days: 1)))) {
      _checkOutDate = date.add(const Duration(days: 1));
    }
    _updatePriceBreakdown();
    notifyListeners();
  }

  void setCheckOutDate(DateTime date) {
    _checkOutDate = date;
    _updatePriceBreakdown();
    notifyListeners();
  }

  void setNumberOfRooms(int rooms) {
    _numberOfRooms = rooms;
    _updatePriceBreakdown();
    notifyListeners();
  }

  void setNumberOfGuests(int guests) {
    _numberOfGuests = guests;
    notifyListeners();
  }

  void setSelectedRoomType(RoomType roomType) {
    _selectedRoomType = roomType;
    _updatePriceBreakdown();
    notifyListeners();
  }

  void setHasBreakfast(bool value) {
    _hasBreakfast = value;
    _updatePriceBreakdown();
    notifyListeners();
  }

  void setHasAirportTransfer(bool value) {
    _hasAirportTransfer = value;
    _updatePriceBreakdown();
    notifyListeners();
  }

  void setSpecialRequests(String? requests) {
    _specialRequests = requests;
    notifyListeners();
  }

  void _updatePriceBreakdown({double discountPercentage = 0}) {
    if (_selectedRoomType == null ||
        _checkInDate == null ||
        _checkOutDate == null) {
      _priceBreakdown = null;
      return;
    }

    _priceBreakdown = _bookingService.calculatePrice(
      roomType: _selectedRoomType!,
      checkInDate: _checkInDate!,
      checkOutDate: _checkOutDate!,
      numberOfRooms: _numberOfRooms,
      hasBreakfast: _hasBreakfast,
      hasAirportTransfer: _hasAirportTransfer,
      discountPercentage: discountPercentage,
    );
    // Don't call notifyListeners here - caller will do it
  }

  void applyMembershipDiscount(double discountPercentage) {
    _updatePriceBreakdown(discountPercentage: discountPercentage);
    notifyListeners();
  }

  Future<bool> createBooking({
    required Hotel hotel,
    required String userId,
    double discountPercentage = 0,
  }) async {
    if (!canProceedToBooking) {
      _errorMessage = 'Please complete all booking details';
      notifyListeners();
      return false;
    }

    _isCreatingBooking = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    final result = await _bookingService.createBooking(
      hotel: hotel,
      roomType: _selectedRoomType!,
      userId: userId,
      checkInDate: _checkInDate!,
      checkOutDate: _checkOutDate!,
      numberOfRooms: _numberOfRooms,
      numberOfGuests: _numberOfGuests,
      hasBreakfast: _hasBreakfast,
      hasAirportTransfer: _hasAirportTransfer,
      specialRequests: _specialRequests,
      discountPercentage: discountPercentage,
    );

    _isCreatingBooking = false;

    if (result.isSuccess) {
      _currentBooking = result.booking;
      _successMessage = 'Booking confirmed successfully!';
      resetBookingForm();
      notifyListeners();
      return true;
    } else {
      _errorMessage = result.errorMessage;
      notifyListeners();
      return false;
    }
  }

  Future<bool> cancelBooking(String bookingId, {String? reason}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _bookingService.cancelBooking(
      bookingId,
      reason: reason,
    );

    _isLoading = false;

    if (result.isSuccess) {
      // Update local lists
      final index = _bookings.indexWhere((b) => b.id == bookingId);
      if (index != -1) {
        _bookings[index] = result.booking!;
      }
      _upcomingBookings.removeWhere((b) => b.id == bookingId);
      _pastBookings.add(result.booking!);
      _successMessage = 'Booking cancelled successfully';
      notifyListeners();
      return true;
    } else {
      _errorMessage = result.errorMessage;
      notifyListeners();
      return false;
    }
  }

  void resetBookingForm() {
    _checkInDate = null;
    _checkOutDate = null;
    _numberOfRooms = 1;
    _numberOfGuests = 2;
    _selectedRoomType = null;
    _hasBreakfast = false;
    _hasAirportTransfer = false;
    _specialRequests = null;
    _priceBreakdown = null;
    notifyListeners();
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void initializeBookingDates() {
    final now = DateTime.now();
    _checkInDate = DateTime(now.year, now.month, now.day + 1);
    _checkOutDate = DateTime(now.year, now.month, now.day + 2);
    notifyListeners();
  }
}
