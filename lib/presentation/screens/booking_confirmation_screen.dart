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
import 'booking_success_screen.dart';

class BookingConfirmationScreen extends StatefulWidget {
  final Hotel hotel;

  const BookingConfirmationScreen({super.key, required this.hotel});

  @override
  State<BookingConfirmationScreen> createState() =>
      _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState extends State<BookingConfirmationScreen> {
  int _selectedPaymentMethod = 0;

  Future<void> _confirmBooking() async {
    final authProvider = context.read<AuthProvider>();
    final bookingProvider = context.read<BookingProvider>();

    if (authProvider.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login to complete booking'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final success = await bookingProvider.createBooking(
      hotel: widget.hotel,
      userId: authProvider.user!.id,
      discountPercentage: authProvider.user!.discountPercentage,
    );

    if (success && mounted) {
      // Add loyalty points
      if (bookingProvider.currentBooking != null) {
        authProvider.addLoyaltyPoints(
          bookingProvider.currentBooking!.loyaltyPointsEarned,
        );
      }

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) =>
              BookingSuccessScreen(booking: bookingProvider.currentBooking!),
        ),
        (route) => route.isFirst,
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(bookingProvider.errorMessage ?? 'Booking failed'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookingProvider = context.watch<BookingProvider>();
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;
    final dateFormat = DateFormat('EEE, MMM dd, yyyy');
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Confirm Booking')),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 100,
                        height: 100,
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
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isDarkMode
                                    ? AppColors.textPrimaryDark
                                    : AppColors.textPrimaryLight,
                              ),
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
                                Expanded(
                                  child: Text(
                                    widget.hotel.locationString,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDarkMode
                                          ? AppColors.grey400
                                          : AppColors.grey600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Divider(
                    height: 24,
                    color: isDarkMode ? AppColors.grey700 : AppColors.grey200,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Check-in',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDarkMode
                                    ? AppColors.grey400
                                    : AppColors.grey500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              dateFormat.format(bookingProvider.checkInDate!),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isDarkMode
                                    ? AppColors.textPrimaryDark
                                    : AppColors.textPrimaryLight,
                              ),
                            ),
                            Text(
                              'From 2:00 PM',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDarkMode
                                    ? AppColors.grey400
                                    : AppColors.grey500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusRound,
                          ),
                        ),
                        child: Text(
                          '${bookingProvider.numberOfNights} night${bookingProvider.numberOfNights > 1 ? 's' : ''}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Check-out',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDarkMode
                                    ? AppColors.grey400
                                    : AppColors.grey500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              dateFormat.format(bookingProvider.checkOutDate!),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isDarkMode
                                    ? AppColors.textPrimaryDark
                                    : AppColors.textPrimaryLight,
                              ),
                            ),
                            Text(
                              'Until 11:00 AM',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDarkMode
                                    ? AppColors.grey400
                                    : AppColors.grey500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ).animate().fadeIn().slideY(begin: 0.1),

            // Room Details
            _buildSectionTitle('Room Details'),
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
                  _DetailRow(
                    label: 'Room Type',
                    value: bookingProvider.selectedRoomType?.name ?? '',
                  ),
                  _DetailRow(
                    label: 'Number of Rooms',
                    value: '${bookingProvider.numberOfRooms}',
                  ),
                  _DetailRow(
                    label: 'Guests',
                    value: '${bookingProvider.numberOfGuests}',
                  ),
                  if (bookingProvider.hasBreakfast)
                    const _DetailRow(label: 'Breakfast', value: 'Included'),
                  if (bookingProvider.hasAirportTransfer)
                    const _DetailRow(
                      label: 'Airport Transfer',
                      value: 'Included',
                    ),
                  if (bookingProvider.specialRequests?.isNotEmpty == true)
                    _DetailRow(
                      label: 'Special Requests',
                      value: bookingProvider.specialRequests!,
                    ),
                ],
              ),
            ).animate().fadeIn(delay: 100.ms),

            // Guest Info
            _buildSectionTitle('Guest Information'),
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
                  _DetailRow(label: 'Name', value: user?.name ?? 'Guest'),
                  _DetailRow(
                    label: 'Email',
                    value: user?.email ?? 'Not provided',
                  ),
                  _DetailRow(
                    label: 'Phone',
                    value: user?.phone ?? 'Not provided',
                  ),
                  if (user != null && user.discountPercentage > 0)
                    _DetailRow(
                      label: 'Membership',
                      value:
                          '${user.tierIcon} ${user.membershipTier.toUpperCase()} - ${(user.discountPercentage * 100).toInt()}% off',
                      valueColor: AppColors.success,
                    ),
                ],
              ),
            ).animate().fadeIn(delay: 200.ms),

            // Payment Method
            _buildSectionTitle('Payment Method'),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _PaymentMethodCard(
                    icon: Icons.credit_card,
                    title: 'Credit/Debit Card',
                    subtitle: '**** **** **** 4242',
                    isSelected: _selectedPaymentMethod == 0,
                    onTap: () => setState(() => _selectedPaymentMethod = 0),
                  ),
                  _PaymentMethodCard(
                    icon: Icons.account_balance_wallet,
                    title: 'Digital Wallet',
                    subtitle: 'Apple Pay, Google Pay',
                    isSelected: _selectedPaymentMethod == 1,
                    onTap: () => setState(() => _selectedPaymentMethod = 1),
                  ),
                  _PaymentMethodCard(
                    icon: Icons.money,
                    title: 'Pay at Hotel',
                    subtitle: 'Cash or card on arrival',
                    isSelected: _selectedPaymentMethod == 2,
                    onTap: () => setState(() => _selectedPaymentMethod = 2),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 300.ms),

            const SizedBox(height: 16),

            // Price Breakdown
            _buildSectionTitle('Price Details'),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDarkMode
                    ? AppColors.accent.withOpacity(0.15)
                    : AppColors.accent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppConstants.radiusMD),
                border: Border.all(color: AppColors.accent.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  _PriceLine(
                    label:
                        'Room (${bookingProvider.numberOfRooms} x ${bookingProvider.numberOfNights} nights)',
                    value:
                        '${bookingProvider.priceBreakdown?.roomTotal.toStringAsFixed(0) ?? '0'} TND',
                  ),
                  if (bookingProvider.priceBreakdown?.breakfastTotal != null &&
                      bookingProvider.priceBreakdown!.breakfastTotal > 0)
                    _PriceLine(
                      label: 'Breakfast',
                      value:
                          '${bookingProvider.priceBreakdown!.breakfastTotal.toStringAsFixed(0)} TND',
                    ),
                  if (bookingProvider.priceBreakdown?.airportTransferTotal !=
                          null &&
                      bookingProvider.priceBreakdown!.airportTransferTotal > 0)
                    _PriceLine(
                      label: 'Airport Transfer',
                      value:
                          '${bookingProvider.priceBreakdown!.airportTransferTotal.toStringAsFixed(0)} TND',
                    ),
                  if (user != null && user.discountPercentage > 0)
                    _PriceLine(
                      label:
                          'Member Discount (${(user.discountPercentage * 100).toInt()}%)',
                      value:
                          '-${bookingProvider.priceBreakdown?.discountAmount.toStringAsFixed(0) ?? '0'} TND',
                      valueColor: AppColors.success,
                    ),
                  _PriceLine(
                    label: 'Taxes & Fees',
                    value:
                        '${bookingProvider.priceBreakdown?.taxAmount.toStringAsFixed(0) ?? '0'} TND',
                  ),
                  Divider(
                    height: 20,
                    color: isDarkMode ? AppColors.grey600 : AppColors.grey300,
                  ),
                  _PriceLine(
                    label: 'Total',
                    value:
                        '${bookingProvider.priceBreakdown?.total.toStringAsFixed(0) ?? '0'} TND',
                    isTotal: true,
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 400.ms),

            // Policies
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.infoLight,
                borderRadius: BorderRadius.circular(AppConstants.radiusMD),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.info_outline, color: AppColors.info, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Booking Policies',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.info,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _PolicyItem(
                    icon: Icons.cancel_outlined,
                    text: widget.hotel.hasFreeCancellation
                        ? 'Free cancellation until 24 hours before check-in'
                        : 'Non-refundable reservation',
                  ),
                  const _PolicyItem(
                    icon: Icons.access_time,
                    text: 'Check-in: 2:00 PM | Check-out: 11:00 AM',
                  ),
                  const _PolicyItem(
                    icon: Icons.smoke_free,
                    text: 'Non-smoking rooms available',
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 500.ms),

            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        height: 130,
        padding: const EdgeInsets.all(16),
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Amount',
                  style: TextStyle(
                    fontSize: 16,
                    color: isDarkMode
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
                Text(
                  '${bookingProvider.priceBreakdown?.total.toStringAsFixed(0) ?? '0'} TND',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.accent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: AppGradientButton(
                text: 'Confirm & Pay',
                isLoading: bookingProvider.isCreatingBooking,
                onPressed: _confirmBooking,
              ),
            ),
          ],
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

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: isDarkMode
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color:
                    valueColor ??
                    (isDarkMode
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight),
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentMethodCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withOpacity(isDarkMode ? 0.15 : 0.05)
              : (isDarkMode ? AppColors.cardDark : AppColors.white),
          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : (isDarkMode ? AppColors.grey700 : AppColors.grey200),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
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
                    : (isDarkMode ? AppColors.grey400 : AppColors.grey600),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isDarkMode
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDarkMode ? AppColors.grey400 : AppColors.grey500,
                    ),
                  ),
                ],
              ),
            ),
            Radio(
              value: true,
              groupValue: isSelected,
              onChanged: (_) => onTap(),
              activeColor: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}

class _PriceLine extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;
  final Color? valueColor;

  const _PriceLine({
    required this.label,
    required this.value,
    this.isTotal = false,
    this.valueColor,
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
              color:
                  valueColor ??
                  (isTotal
                      ? AppColors.accent
                      : (isDarkMode
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight)),
            ),
          ),
        ],
      ),
    );
  }
}

class _PolicyItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _PolicyItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.info),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, color: AppColors.info),
            ),
          ),
        ],
      ),
    );
  }
}
