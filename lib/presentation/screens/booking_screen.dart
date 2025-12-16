import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/hotel_model.dart';
import '../providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_network_image.dart';
import 'booking_confirmation_screen.dart';

class BookingScreen extends StatefulWidget {
  final Hotel hotel;

  const BookingScreen({super.key, required this.hotel});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _specialRequestsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bookingProvider = context.read<BookingProvider>();
      if (widget.hotel.roomTypes.isNotEmpty &&
          bookingProvider.selectedRoomType == null) {
        bookingProvider.setSelectedRoomType(widget.hotel.roomTypes.first);
      }
    });
  }

  @override
  void dispose() {
    _specialRequestsController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isCheckIn) async {
    final bookingProvider = context.read<BookingProvider>();
    final now = DateTime.now();

    final initialDate = isCheckIn
        ? (bookingProvider.checkInDate ?? now.add(const Duration(days: 1)))
        : (bookingProvider.checkOutDate ?? now.add(const Duration(days: 2)));

    final firstDate = isCheckIn
        ? now
        : (bookingProvider.checkInDate ?? now).add(const Duration(days: 1));

    final lastDate = now.add(const Duration(days: 365));

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: AppColors.white,
              surface: AppColors.white,
              onSurface: AppColors.textPrimaryLight,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      if (isCheckIn) {
        bookingProvider.setCheckInDate(picked);
      } else {
        bookingProvider.setCheckOutDate(picked);
      }
    }
  }

  void _proceedToConfirmation() {
    final bookingProvider = context.read<BookingProvider>();
    bookingProvider.setSpecialRequests(_specialRequestsController.text);

    final user = context.read<AuthProvider>().user;
    if (user != null) {
      bookingProvider.applyMembershipDiscount(user.discountPercentage);
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BookingConfirmationScreen(hotel: widget.hotel),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookingProvider = context.watch<BookingProvider>();
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Book Your Stay')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hotel Summary
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDarkMode ? AppColors.cardDark : AppColors.white,
                borderRadius: BorderRadius.circular(AppConstants.radiusMD),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDarkMode ? 0.2 : 0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 80,
                    height: 80,
                    child: AppNetworkImage(
                      imageUrl: widget.hotel.mainImage,
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusSM,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.hotel.name,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isDarkMode
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimaryLight,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 14,
                              color: isDarkMode
                                  ? AppColors.grey400
                                  : AppColors.grey500,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              widget.hotel.locationString,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDarkMode
                                    ? AppColors.grey400
                                    : AppColors.grey600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.star,
                              size: 14,
                              color: AppColors.starFilled,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${widget.hotel.rating} (${widget.hotel.reviewCount} reviews)',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDarkMode
                                    ? AppColors.grey400
                                    : AppColors.grey600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn().slideY(begin: 0.1),

            // Date Selection
            _buildSectionTitle('Select Dates'),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _DateSelector(
                      label: 'Check-in',
                      date: bookingProvider.checkInDate,
                      onTap: () => _selectDate(context, true),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    child: const Icon(
                      Icons.arrow_forward,
                      color: AppColors.grey400,
                    ),
                  ),
                  Expanded(
                    child: _DateSelector(
                      label: 'Check-out',
                      date: bookingProvider.checkOutDate,
                      onTap: () => _selectDate(context, false),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 100.ms),

            if (bookingProvider.numberOfNights > 0)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Text(
                  '${bookingProvider.numberOfNights} night${bookingProvider.numberOfNights > 1 ? 's' : ''} selected',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

            const SizedBox(height: 16),

            // Room Type Selection
            _buildSectionTitle('Select Room Type'),
            SizedBox(
              height: 160,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: widget.hotel.roomTypes.length,
                itemBuilder: (context, index) {
                  final room = widget.hotel.roomTypes[index];
                  final isSelected =
                      bookingProvider.selectedRoomType?.id == room.id;
                  return _RoomTypeSelector(
                    roomType: room,
                    isSelected: isSelected,
                    onTap: () => bookingProvider.setSelectedRoomType(room),
                  );
                },
              ),
            ).animate().fadeIn(delay: 200.ms),

            const SizedBox(height: 16),

            // Guests & Rooms
            _buildSectionTitle('Guests & Rooms'),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDarkMode ? AppColors.cardDark : AppColors.white,
                borderRadius: BorderRadius.circular(AppConstants.radiusMD),
                border: Border.all(
                  color: isDarkMode ? AppColors.grey700 : AppColors.grey200,
                ),
              ),
              child: Column(
                children: [
                  _CounterRow(
                    label: 'Rooms',
                    value: bookingProvider.numberOfRooms,
                    onDecrement: () {
                      if (bookingProvider.numberOfRooms > 1) {
                        bookingProvider.setNumberOfRooms(
                          bookingProvider.numberOfRooms - 1,
                        );
                      }
                    },
                    onIncrement: () {
                      final maxRooms =
                          bookingProvider.selectedRoomType?.availableRooms ??
                          10;
                      if (bookingProvider.numberOfRooms < maxRooms) {
                        bookingProvider.setNumberOfRooms(
                          bookingProvider.numberOfRooms + 1,
                        );
                      }
                    },
                  ),
                  Divider(
                    height: 24,
                    color: isDarkMode ? AppColors.grey700 : AppColors.grey200,
                  ),
                  _CounterRow(
                    label: 'Guests',
                    value: bookingProvider.numberOfGuests,
                    onDecrement: () {
                      if (bookingProvider.numberOfGuests > 1) {
                        bookingProvider.setNumberOfGuests(
                          bookingProvider.numberOfGuests - 1,
                        );
                      }
                    },
                    onIncrement: () {
                      final maxGuests =
                          (bookingProvider.selectedRoomType?.maxGuests ?? 2) *
                          bookingProvider.numberOfRooms;
                      if (bookingProvider.numberOfGuests < maxGuests) {
                        bookingProvider.setNumberOfGuests(
                          bookingProvider.numberOfGuests + 1,
                        );
                      }
                    },
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 300.ms),

            const SizedBox(height: 16),

            // Add-ons
            _buildSectionTitle('Add-ons'),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isDarkMode ? AppColors.cardDark : AppColors.white,
                borderRadius: BorderRadius.circular(AppConstants.radiusMD),
                border: Border.all(
                  color: isDarkMode ? AppColors.grey700 : AppColors.grey200,
                ),
              ),
              child: Column(
                children: [
                  _AddOnTile(
                    icon: Icons.restaurant,
                    title: 'Breakfast',
                    subtitle: '25 TND per room per night',
                    isSelected: bookingProvider.hasBreakfast,
                    onChanged: (value) =>
                        bookingProvider.setHasBreakfast(value),
                  ),
                  Divider(
                    height: 1,
                    color: isDarkMode ? AppColors.grey700 : AppColors.grey200,
                  ),
                  _AddOnTile(
                    icon: Icons.airport_shuttle,
                    title: 'Airport Transfer',
                    subtitle: '50 TND (round trip)',
                    isSelected: bookingProvider.hasAirportTransfer,
                    onChanged: (value) =>
                        bookingProvider.setHasAirportTransfer(value),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 400.ms),

            const SizedBox(height: 16),

            // Special Requests
            _buildSectionTitle('Special Requests (Optional)'),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _specialRequestsController,
                maxLines: 3,
                style: TextStyle(
                  color: isDarkMode
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                ),
                decoration: InputDecoration(
                  hintText:
                      'Any special requests? (e.g., high floor, late check-out)',
                  hintStyle: TextStyle(
                    color: isDarkMode ? AppColors.grey500 : AppColors.grey400,
                  ),
                  filled: true,
                  fillColor: isDarkMode ? AppColors.cardDark : AppColors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppConstants.radiusMD),
                    borderSide: BorderSide(
                      color: isDarkMode ? AppColors.grey700 : AppColors.grey300,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppConstants.radiusMD),
                    borderSide: BorderSide(
                      color: isDarkMode ? AppColors.grey700 : AppColors.grey300,
                    ),
                  ),
                ),
              ),
            ).animate().fadeIn(delay: 500.ms),

            const SizedBox(height: 24),

            // Price Summary
            if (bookingProvider.priceBreakdown != null)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDarkMode
                      ? AppColors.primary.withOpacity(0.15)
                      : AppColors.primary.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(AppConstants.radiusMD),
                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    _PriceLine(
                      label:
                          '${bookingProvider.selectedRoomType?.name ?? 'Room'} x ${bookingProvider.numberOfRooms} x ${bookingProvider.numberOfNights} nights',
                      value:
                          '${bookingProvider.priceBreakdown!.roomTotal.toStringAsFixed(0)} TND',
                    ),
                    if (bookingProvider.priceBreakdown!.breakfastTotal > 0)
                      _PriceLine(
                        label: 'Breakfast',
                        value:
                            '${bookingProvider.priceBreakdown!.breakfastTotal.toStringAsFixed(0)} TND',
                      ),
                    if (bookingProvider.priceBreakdown!.airportTransferTotal >
                        0)
                      _PriceLine(
                        label: 'Airport Transfer',
                        value:
                            '${bookingProvider.priceBreakdown!.airportTransferTotal.toStringAsFixed(0)} TND',
                      ),
                    _PriceLine(
                      label:
                          'Taxes & Fees (${(bookingProvider.priceBreakdown!.taxRate * 100).toInt()}%)',
                      value:
                          '${bookingProvider.priceBreakdown!.taxAmount.toStringAsFixed(0)} TND',
                    ),
                    const Divider(height: 16),
                    _PriceLine(
                      label: 'Total',
                      value:
                          '${bookingProvider.priceBreakdown!.total.toStringAsFixed(0)} TND',
                      isTotal: true,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.card_giftcard,
                          size: 16,
                          color: AppColors.success,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Earn ${bookingProvider.priceBreakdown!.loyaltyPointsEarned} loyalty points',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 600.ms),

            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        height: 80,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: isDarkMode ? AppColors.surfaceDark : AppColors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDarkMode ? 0.3 : 0.1),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: AppGradientButton(
          text: 'Continue to Payment',
          onPressed: bookingProvider.canProceedToBooking
              ? _proceedToConfirmation
              : null,
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: isDarkMode
              ? AppColors.textPrimaryDark
              : AppColors.textPrimaryLight,
        ),
      ),
    );
  }
}

class _DateSelector extends StatelessWidget {
  final String label;
  final DateTime? date;
  final VoidCallback onTap;

  const _DateSelector({
    required this.label,
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('EEE, MMM dd');
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDarkMode ? AppColors.cardDark : AppColors.white,
          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
          border: Border.all(
            color: isDarkMode ? AppColors.grey700 : AppColors.grey200,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isDarkMode ? AppColors.grey400 : AppColors.grey500,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    date != null ? dateFormat.format(date!) : 'Select date',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: date != null
                          ? (isDarkMode
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimaryLight)
                          : AppColors.grey400,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RoomTypeSelector extends StatelessWidget {
  final RoomType roomType;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoomTypeSelector({
    required this.roomType,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 200,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: isDarkMode ? AppColors.cardDark : AppColors.white,
          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : (isDarkMode ? AppColors.grey700 : AppColors.grey200),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                SizedBox(
                  height: 80,
                  width: double.infinity,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppConstants.radiusMD - 1),
                    ),
                    child: AppNetworkImage(
                      imageUrl: roomType.images.isNotEmpty
                          ? roomType.images.first
                          : 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800',
                      borderRadius: BorderRadius.zero,
                    ),
                  ),
                ),
                if (isSelected)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        size: 14,
                        color: AppColors.white,
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    roomType.name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${roomType.formattedPrice}/night',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CounterRow extends StatelessWidget {
  final String label;
  final int value;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _CounterRow({
    required this.label,
    required this.value,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            color: isDarkMode
                ? AppColors.textPrimaryDark
                : AppColors.textPrimaryLight,
          ),
        ),
        Row(
          children: [
            IconButton(
              onPressed: onDecrement,
              icon: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isDarkMode ? AppColors.grey600 : AppColors.grey300,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.remove,
                  size: 18,
                  color: isDarkMode
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                ),
              ),
            ),
            SizedBox(
              width: 40,
              child: Text(
                value.toString(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                ),
              ),
            ),
            IconButton(
              onPressed: onIncrement,
              icon: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.add, size: 18, color: AppColors.white),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _AddOnTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final ValueChanged<bool> onChanged;

  const _AddOnTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withOpacity(0.1)
              : (isDarkMode ? AppColors.grey800 : AppColors.grey100),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: isSelected
              ? AppColors.primary
              : (isDarkMode ? AppColors.grey400 : AppColors.grey500),
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: isDarkMode
              ? AppColors.textPrimaryDark
              : AppColors.textPrimaryLight,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: isDarkMode
              ? AppColors.textSecondaryDark
              : AppColors.textSecondaryLight,
        ),
      ),
      trailing: Switch(
        value: isSelected,
        onChanged: onChanged,
        activeThumbColor: AppColors.primary,
      ),
    );
  }
}

class _PriceLine extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;

  const _PriceLine({
    required this.label,
    required this.value,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal
                  ? (isDarkMode
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight)
                  : (isDarkMode
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? 20 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
              color: isTotal
                  ? AppColors.accent
                  : (isDarkMode
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight),
            ),
          ),
        ],
      ),
    );
  }
}
