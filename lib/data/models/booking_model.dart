import 'hotel_model.dart';

enum BookingStatus {
  pending,
  confirmed,
  checkedIn,
  checkedOut,
  cancelled,
  refunded,
}

extension BookingStatusExtension on BookingStatus {
  String get displayName {
    switch (this) {
      case BookingStatus.pending:
        return 'Pending';
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.checkedIn:
        return 'Checked In';
      case BookingStatus.checkedOut:
        return 'Completed';
      case BookingStatus.cancelled:
        return 'Cancelled';
      case BookingStatus.refunded:
        return 'Refunded';
    }
  }

  String get icon {
    switch (this) {
      case BookingStatus.pending:
        return '⏳';
      case BookingStatus.confirmed:
        return '✅';
      case BookingStatus.checkedIn:
        return '🔑';
      case BookingStatus.checkedOut:
        return '🏁';
      case BookingStatus.cancelled:
        return '❌';
      case BookingStatus.refunded:
        return '💰';
    }
  }

  bool get isActive =>
      this == BookingStatus.pending ||
      this == BookingStatus.confirmed ||
      this == BookingStatus.checkedIn;

  bool get canCancel =>
      this == BookingStatus.pending || this == BookingStatus.confirmed;
}

class Booking {
  final String id;
  final String hotelId;
  final String userId;
  final String hotelName;
  final String hotelImage;
  final String hotelCity;
  final RoomType roomType;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final int numberOfRooms;
  final int numberOfGuests;
  final double roomPrice;
  final double taxAmount;
  final double discountAmount;
  final double totalPrice;
  final BookingStatus status;
  final DateTime createdAt;
  final String? specialRequests;
  final bool hasBreakfast;
  final bool hasAirportTransfer;
  final String? cancellationReason;
  final int loyaltyPointsEarned;

  const Booking({
    required this.id,
    required this.hotelId,
    required this.userId,
    required this.hotelName,
    required this.hotelImage,
    required this.hotelCity,
    required this.roomType,
    required this.checkInDate,
    required this.checkOutDate,
    required this.numberOfRooms,
    required this.numberOfGuests,
    required this.roomPrice,
    required this.taxAmount,
    this.discountAmount = 0,
    required this.totalPrice,
    required this.status,
    required this.createdAt,
    this.specialRequests,
    this.hasBreakfast = false,
    this.hasAirportTransfer = false,
    this.cancellationReason,
    this.loyaltyPointsEarned = 0,
  });

  int get numberOfNights => checkOutDate.difference(checkInDate).inDays;

  bool get isUpcoming => status.isActive && checkInDate.isAfter(DateTime.now());

  bool get isOngoing =>
      status == BookingStatus.checkedIn ||
      (status == BookingStatus.confirmed &&
          checkInDate.isBefore(DateTime.now()) &&
          checkOutDate.isAfter(DateTime.now()));

  bool get isPast =>
      status == BookingStatus.checkedOut ||
      status == BookingStatus.cancelled ||
      status == BookingStatus.refunded ||
      checkOutDate.isBefore(DateTime.now());

  Booking copyWith({
    String? id,
    String? hotelId,
    String? userId,
    String? hotelName,
    String? hotelImage,
    String? hotelCity,
    RoomType? roomType,
    DateTime? checkInDate,
    DateTime? checkOutDate,
    int? numberOfRooms,
    int? numberOfGuests,
    double? roomPrice,
    double? taxAmount,
    double? discountAmount,
    double? totalPrice,
    BookingStatus? status,
    DateTime? createdAt,
    String? specialRequests,
    bool? hasBreakfast,
    bool? hasAirportTransfer,
    String? cancellationReason,
    int? loyaltyPointsEarned,
  }) {
    return Booking(
      id: id ?? this.id,
      hotelId: hotelId ?? this.hotelId,
      userId: userId ?? this.userId,
      hotelName: hotelName ?? this.hotelName,
      hotelImage: hotelImage ?? this.hotelImage,
      hotelCity: hotelCity ?? this.hotelCity,
      roomType: roomType ?? this.roomType,
      checkInDate: checkInDate ?? this.checkInDate,
      checkOutDate: checkOutDate ?? this.checkOutDate,
      numberOfRooms: numberOfRooms ?? this.numberOfRooms,
      numberOfGuests: numberOfGuests ?? this.numberOfGuests,
      roomPrice: roomPrice ?? this.roomPrice,
      taxAmount: taxAmount ?? this.taxAmount,
      discountAmount: discountAmount ?? this.discountAmount,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      specialRequests: specialRequests ?? this.specialRequests,
      hasBreakfast: hasBreakfast ?? this.hasBreakfast,
      hasAirportTransfer: hasAirportTransfer ?? this.hasAirportTransfer,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      loyaltyPointsEarned: loyaltyPointsEarned ?? this.loyaltyPointsEarned,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hotelId': hotelId,
      'userId': userId,
      'hotelName': hotelName,
      'hotelImage': hotelImage,
      'hotelCity': hotelCity,
      'roomType': roomType.toJson(),
      'checkInDate': checkInDate.toIso8601String(),
      'checkOutDate': checkOutDate.toIso8601String(),
      'numberOfRooms': numberOfRooms,
      'numberOfGuests': numberOfGuests,
      'roomPrice': roomPrice,
      'taxAmount': taxAmount,
      'discountAmount': discountAmount,
      'totalPrice': totalPrice,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'specialRequests': specialRequests,
      'hasBreakfast': hasBreakfast,
      'hasAirportTransfer': hasAirportTransfer,
      'cancellationReason': cancellationReason,
      'loyaltyPointsEarned': loyaltyPointsEarned,
    };
  }

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as String,
      hotelId: json['hotelId'] as String,
      userId: json['userId'] as String,
      hotelName: json['hotelName'] as String,
      hotelImage: json['hotelImage'] as String,
      hotelCity: json['hotelCity'] as String,
      roomType: RoomType.fromJson(json['roomType'] as Map<String, dynamic>),
      checkInDate: DateTime.parse(json['checkInDate'] as String),
      checkOutDate: DateTime.parse(json['checkOutDate'] as String),
      numberOfRooms: json['numberOfRooms'] as int,
      numberOfGuests: json['numberOfGuests'] as int,
      roomPrice: (json['roomPrice'] as num).toDouble(),
      taxAmount: (json['taxAmount'] as num).toDouble(),
      discountAmount: (json['discountAmount'] as num?)?.toDouble() ?? 0,
      totalPrice: (json['totalPrice'] as num).toDouble(),
      status: BookingStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => BookingStatus.pending,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      specialRequests: json['specialRequests'] as String?,
      hasBreakfast: json['hasBreakfast'] as bool? ?? false,
      hasAirportTransfer: json['hasAirportTransfer'] as bool? ?? false,
      cancellationReason: json['cancellationReason'] as String?,
      loyaltyPointsEarned: json['loyaltyPointsEarned'] as int? ?? 0,
    );
  }
}
