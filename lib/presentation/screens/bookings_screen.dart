import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import '../widgets/booking_card.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBookings();
    });
  }

  void _loadBookings() {
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      context.read<BookingProvider>().loadUserBookings(user.id);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showCancelDialog(String bookingId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Booking'),
        content: const Text(
          'Are you sure you want to cancel this booking? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Keep Booking'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<BookingProvider>().cancelBooking(bookingId);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Cancel Booking'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookingProvider = context.watch<BookingProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookings'),
        automaticallyImplyLeading: false,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.grey500,
          indicatorColor: AppColors.primary,
          tabs: [
            Tab(text: 'Upcoming (${bookingProvider.upcomingBookings.length})'),
            Tab(text: 'Past (${bookingProvider.pastBookings.length})'),
          ],
        ),
      ),
      body: bookingProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                // Upcoming Tab
                bookingProvider.upcomingBookings.isEmpty
                    ? _buildEmptyState(isUpcoming: true)
                    : RefreshIndicator(
                        onRefresh: () async => _loadBookings(),
                        child: ListView.builder(
                          padding: const EdgeInsets.only(top: 8, bottom: 100),
                          itemCount: bookingProvider.upcomingBookings.length,
                          itemBuilder: (context, index) {
                            final booking =
                                bookingProvider.upcomingBookings[index];
                            return BookingCard(
                              booking: booking,
                              onTap: () {
                                // Navigate to booking details
                              },
                              onCancelTap: () => _showCancelDialog(booking.id),
                            );
                          },
                        ),
                      ),
                // Past Tab
                bookingProvider.pastBookings.isEmpty
                    ? _buildEmptyState(isUpcoming: false)
                    : RefreshIndicator(
                        onRefresh: () async => _loadBookings(),
                        child: ListView.builder(
                          padding: const EdgeInsets.only(top: 8, bottom: 100),
                          itemCount: bookingProvider.pastBookings.length,
                          itemBuilder: (context, index) {
                            final booking = bookingProvider.pastBookings[index];
                            return BookingCard(
                              booking: booking,
                              onTap: () {
                                // Navigate to booking details
                              },
                            );
                          },
                        ),
                      ),
              ],
            ),
    );
  }

  Widget _buildEmptyState({required bool isUpcoming}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.grey100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isUpcoming ? Icons.calendar_today_outlined : Icons.history,
                size: 64,
                color: AppColors.grey400,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              isUpcoming ? 'No Upcoming Bookings' : 'No Past Bookings',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isUpcoming
                  ? 'Start planning your next adventure and book a stay!'
                  : 'Your completed and cancelled bookings will appear here.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondaryLight,
              ),
            ),
            if (isUpcoming) ...[
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () {
                  // Navigate to explore
                },
                icon: const Icon(Icons.search),
                label: const Text('Explore Hotels'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
