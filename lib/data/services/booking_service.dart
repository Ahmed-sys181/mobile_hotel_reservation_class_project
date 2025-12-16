import 'package:uuid/uuid.dart';
import '../models/booking_model.dart';
import '../models/hotel_model.dart';

class BookingService {
  static final BookingService _instance = BookingService._internal();
  factory BookingService() => _instance;
  BookingService._internal();

  final _uuid = const Uuid();
  final List<Booking> _bookings = [];

  static const double taxRate = 0.12; // 12% tax
  static const double breakfastPrice = 25.0;
  static const double airportTransferPrice = 50.0;

  Future<List<Booking>> getUserBookings(String userId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _bookings.where((b) => b.userId == userId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<List<Booking>> getUpcomingBookings(String userId) async {
    final allBookings = await getUserBookings(userId);
    return allBookings.where((b) => b.isUpcoming).toList();
  }

  Future<List<Booking>> getPastBookings(String userId) async {
    final allBookings = await getUserBookings(userId);
    return allBookings.where((b) => b.isPast).toList();
  }

  Future<Booking?> getBookingById(String bookingId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _bookings.firstWhere((b) => b.id == bookingId);
    } catch (e) {
      return null;
    }
  }

  BookingPriceBreakdown calculatePrice({
    required RoomType roomType,
    required DateTime checkInDate,
    required DateTime checkOutDate,
    required int numberOfRooms,
    bool hasBreakfast = false,
    bool hasAirportTransfer = false,
    double discountPercentage = 0,
  }) {
    final numberOfNights = checkOutDate.difference(checkInDate).inDays;
    final roomTotal = roomType.pricePerNight * numberOfRooms * numberOfNights;

    double extras = 0;
    if (hasBreakfast) {
      extras += breakfastPrice * numberOfRooms * numberOfNights;
    }
    if (hasAirportTransfer) {
      extras += airportTransferPrice;
    }

    final subtotal = roomTotal + extras;
    final discount = subtotal * discountPercentage;
    final afterDiscount = subtotal - discount;
    final tax = afterDiscount * taxRate;
    final total = afterDiscount + tax;
    final loyaltyPoints = (total / 10).round(); // 1 point per $10

    return BookingPriceBreakdown(
      numberOfNights: numberOfNights,
      roomPrice: roomType.pricePerNight,
      numberOfRooms: numberOfRooms,
      roomTotal: roomTotal,
      breakfastTotal: hasBreakfast
          ? breakfastPrice * numberOfRooms * numberOfNights
          : 0,
      airportTransferTotal: hasAirportTransfer ? airportTransferPrice : 0,
      subtotal: subtotal,
      discountAmount: discount,
      discountPercentage: discountPercentage,
      taxAmount: tax,
      taxRate: taxRate,
      total: total,
      loyaltyPointsEarned: loyaltyPoints,
    );
  }

  Future<BookingResult> createBooking({
    required Hotel hotel,
    required RoomType roomType,
    required String userId,
    required DateTime checkInDate,
    required DateTime checkOutDate,
    required int numberOfRooms,
    required int numberOfGuests,
    bool hasBreakfast = false,
    bool hasAirportTransfer = false,
    String? specialRequests,
    double discountPercentage = 0,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    // Validation
    if (checkInDate.isBefore(
      DateTime.now().subtract(const Duration(days: 1)),
    )) {
      return BookingResult.failure('Check-in date cannot be in the past');
    }

    if (checkOutDate.isBefore(checkInDate) ||
        checkOutDate.isAtSameMomentAs(checkInDate)) {
      return BookingResult.failure(
        'Check-out date must be after check-in date',
      );
    }

    if (numberOfRooms > roomType.availableRooms) {
      return BookingResult.failure('Not enough rooms available');
    }

    final priceBreakdown = calculatePrice(
      roomType: roomType,
      checkInDate: checkInDate,
      checkOutDate: checkOutDate,
      numberOfRooms: numberOfRooms,
      hasBreakfast: hasBreakfast,
      hasAirportTransfer: hasAirportTransfer,
      discountPercentage: discountPercentage,
    );

    final booking = Booking(
      id: 'BK${_uuid.v4().substring(0, 8).toUpperCase()}',
      hotelId: hotel.id,
      userId: userId,
      hotelName: hotel.name,
      hotelImage: hotel.mainImage,
      hotelCity: hotel.city,
      roomType: roomType,
      checkInDate: checkInDate,
      checkOutDate: checkOutDate,
      numberOfRooms: numberOfRooms,
      numberOfGuests: numberOfGuests,
      roomPrice: priceBreakdown.roomTotal,
      taxAmount: priceBreakdown.taxAmount,
      discountAmount: priceBreakdown.discountAmount,
      totalPrice: priceBreakdown.total,
      status: BookingStatus.confirmed,
      createdAt: DateTime.now(),
      specialRequests: specialRequests,
      hasBreakfast: hasBreakfast,
      hasAirportTransfer: hasAirportTransfer,
      loyaltyPointsEarned: priceBreakdown.loyaltyPointsEarned,
    );

    _bookings.add(booking);
    return BookingResult.success(booking);
  }

  Future<BookingResult> cancelBooking(
    String bookingId, {
    String? reason,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index == -1) {
      return BookingResult.failure('Booking not found');
    }

    final booking = _bookings[index];
    if (!booking.status.canCancel) {
      return BookingResult.failure('This booking cannot be cancelled');
    }

    final updatedBooking = booking.copyWith(
      status: BookingStatus.cancelled,
      cancellationReason: reason,
    );

    _bookings[index] = updatedBooking;
    return BookingResult.success(updatedBooking);
  }

  Future<BookingResult> updateBookingStatus(
    String bookingId,
    BookingStatus newStatus,
  ) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index == -1) {
      return BookingResult.failure('Booking not found');
    }

    final updatedBooking = _bookings[index].copyWith(status: newStatus);
    _bookings[index] = updatedBooking;
    return BookingResult.success(updatedBooking);
  }
}

class BookingPriceBreakdown {
  final int numberOfNights;
  final double roomPrice;
  final int numberOfRooms;
  final double roomTotal;
  final double breakfastTotal;
  final double airportTransferTotal;
  final double subtotal;
  final double discountAmount;
  final double discountPercentage;
  final double taxAmount;
  final double taxRate;
  final double total;
  final int loyaltyPointsEarned;

  const BookingPriceBreakdown({
    required this.numberOfNights,
    required this.roomPrice,
    required this.numberOfRooms,
    required this.roomTotal,
    required this.breakfastTotal,
    required this.airportTransferTotal,
    required this.subtotal,
    required this.discountAmount,
    required this.discountPercentage,
    required this.taxAmount,
    required this.taxRate,
    required this.total,
    required this.loyaltyPointsEarned,
  });
}

class BookingResult {
  final bool isSuccess;
  final Booking? booking;
  final String? errorMessage;

  BookingResult._({required this.isSuccess, this.booking, this.errorMessage});

  factory BookingResult.success(Booking booking) {
    return BookingResult._(isSuccess: true, booking: booking);
  }

  factory BookingResult.failure(String message) {
    return BookingResult._(isSuccess: false, errorMessage: message);
  }
}
