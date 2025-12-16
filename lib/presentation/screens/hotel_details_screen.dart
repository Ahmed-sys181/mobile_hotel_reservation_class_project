import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/hotel_model.dart';
import '../../data/models/review_model.dart';
import '../providers/hotel_provider.dart';
import '../providers/booking_provider.dart';
import '../widgets/common/app_network_image.dart';
import '../widgets/common/app_button.dart';
import 'booking_screen.dart';

class HotelDetailsScreen extends StatefulWidget {
  final String hotelId;

  const HotelDetailsScreen({super.key, required this.hotelId});

  @override
  State<HotelDetailsScreen> createState() => _HotelDetailsScreenState();
}

class _HotelDetailsScreenState extends State<HotelDetailsScreen> {
  final _pageController = PageController();
  int _currentImageIndex = 0; // ignore: unused_field

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HotelProvider>().loadHotelDetails(widget.hotelId);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _navigateToBooking(Hotel hotel) {
    final bookingProvider = context.read<BookingProvider>();
    bookingProvider.resetBookingForm();
    bookingProvider.initializeBookingDates();

    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => BookingScreen(hotel: hotel)));
  }

  @override
  Widget build(BuildContext context) {
    final hotelProvider = context.watch<HotelProvider>();
    final hotel = hotelProvider.selectedHotel;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    if (hotelProvider.isLoadingDetails || hotel == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: isDarkMode
          ? AppColors.backgroundDark
          : AppColors.backgroundLight,
      body: CustomScrollView(
        slivers: [
          // Image Gallery
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            stretch: true,
            backgroundColor: isDarkMode
                ? AppColors.surfaceDark
                : AppColors.white,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: isDarkMode
                    ? AppColors.cardDark
                    : AppColors.white,
                child: IconButton(
                  icon: Icon(
                    Icons.arrow_back,
                    color: isDarkMode
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: CircleAvatar(
                  backgroundColor: isDarkMode
                      ? AppColors.cardDark
                      : AppColors.white,
                  child: IconButton(
                    icon: Icon(
                      hotelProvider.isFavorite(hotel.id)
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: hotelProvider.isFavorite(hotel.id)
                          ? AppColors.error
                          : (isDarkMode
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimaryLight),
                    ),
                    onPressed: () => hotelProvider.toggleFavorite(hotel.id),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: CircleAvatar(
                  backgroundColor: isDarkMode
                      ? AppColors.cardDark
                      : AppColors.white,
                  child: IconButton(
                    icon: Icon(
                      Icons.share_outlined,
                      color: isDarkMode
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                    onPressed: () {},
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                children: [
                  PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        _currentImageIndex = index;
                      });
                    },
                    itemCount: hotel.images.length,
                    itemBuilder: (context, index) {
                      return AppNetworkImage(
                        imageUrl: hotel.images[index],
                        borderRadius: BorderRadius.zero,
                      );
                    },
                  ),
                  Positioned(
                    bottom: 16,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: SmoothPageIndicator(
                        controller: _pageController,
                        count: hotel.images.length,
                        effect: const WormEffect(
                          dotHeight: 8,
                          dotWidth: 8,
                          activeDotColor: AppColors.white,
                          dotColor: AppColors.grey400,
                        ),
                      ),
                    ),
                  ),
                  if (hotel.hasDiscount)
                    Positioned(
                      top: 100,
                      left: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusSM,
                          ),
                        ),
                        child: Text(
                          '-${hotel.discountPercentage}% OFF',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Hotel Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category & Name
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusSM,
                          ),
                        ),
                        child: Text(
                          '${hotel.category.icon} ${hotel.category.displayName}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (hotel.hasFreeCancellation)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.success.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusSM,
                            ),
                          ),
                          child: const Text(
                            '✓ Free Cancellation',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.success,
                            ),
                          ),
                        ),
                    ],
                  ).animate().fadeIn(),
                  const SizedBox(height: 12),
                  Text(
                    hotel.name,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.1),
                  const SizedBox(height: 8),
                  // Location
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: isDarkMode
                            ? AppColors.grey400
                            : AppColors.grey500,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${hotel.address}, ${hotel.locationString}',
                          style: TextStyle(
                            fontSize: 14,
                            color: isDarkMode
                                ? AppColors.grey400
                                : AppColors.grey600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Rating
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusSM,
                          ),
                        ),
                        child: Text(
                          hotel.rating.toString(),
                          style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      RatingBarIndicator(
                        rating: hotel.rating,
                        itemBuilder: (context, index) =>
                            const Icon(Icons.star, color: AppColors.starFilled),
                        itemCount: 5,
                        itemSize: 18,
                        unratedColor: AppColors.starEmpty,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '(${hotel.reviewCount} reviews)',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.grey500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Description
                  Text(
                    'About',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    hotel.description,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: isDarkMode
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Amenities
                  Text(
                    'Amenities',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildAmenitiesGrid(hotel.amenities),
                  const SizedBox(height: 24),
                  // Room Types
                  Text(
                    'Available Rooms',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...hotel.roomTypes.map(
                    (room) => _RoomTypeCard(
                      roomType: room,
                      onSelect: () => _navigateToBooking(hotel),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Reviews Summary
                  if (hotelProvider.ratingSummary != null) ...[
                    _buildReviewsSummary(hotelProvider.ratingSummary!),
                    const SizedBox(height: 16),
                  ],
                  // Reviews List
                  if (hotelProvider.hotelReviews.isNotEmpty) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Guest Reviews',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDarkMode
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimaryLight,
                          ),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: const Text('See All'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...hotelProvider.hotelReviews
                        .take(3)
                        .map((review) => _ReviewCard(review: review)),
                  ],
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(hotel),
    );
  }

  Widget _buildAmenitiesGrid(List<String> amenities) {
    final amenityIcons = {
      'Free WiFi': Icons.wifi,
      'Pool': Icons.pool,
      'Spa': Icons.spa,
      'Gym': Icons.fitness_center,
      'Restaurant': Icons.restaurant,
      'Bar': Icons.local_bar,
      'Room Service': Icons.room_service,
      'Parking': Icons.local_parking,
      'Airport Shuttle': Icons.airport_shuttle,
      'Pet Friendly': Icons.pets,
      'Beach Access': Icons.beach_access,
      'Golf Course': Icons.golf_course,
      'Tennis Court': Icons.sports_tennis,
      'Kids Club': Icons.child_care,
      'Garden': Icons.park,
    };

    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: amenities.map((amenity) {
        return SizedBox(
          width: (MediaQuery.of(context).size.width - 72) / 4,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.grey100,
                  borderRadius: BorderRadius.circular(AppConstants.radiusMD),
                ),
                child: Icon(
                  amenityIcons[amenity] ?? Icons.check_circle_outline,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                amenity,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondaryLight,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildReviewsSummary(dynamic summary) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.grey100,
        borderRadius: BorderRadius.circular(AppConstants.radiusMD),
      ),
      child: Row(
        children: [
          Column(
            children: [
              Text(
                summary.overall.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              Text(
                summary.ratingText,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              Text(
                '${summary.totalReviews} reviews',
                style: const TextStyle(fontSize: 12, color: AppColors.grey500),
              ),
            ],
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              children: [
                _buildRatingBar('Cleanliness', summary.cleanliness),
                _buildRatingBar('Comfort', summary.comfort),
                _buildRatingBar('Location', summary.location),
                _buildRatingBar('Staff', summary.staff),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingBar(String label, double rating) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondaryLight,
              ),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: rating / 5,
                backgroundColor: AppColors.grey300,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.accent,
                ),
                minHeight: 6,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            rating.toStringAsFixed(1),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(Hotel hotel) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: hotel.hasDiscount ? 90 : 80,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (hotel.hasDiscount)
                Text(
                  '${hotel.originalPrice!.toStringAsFixed(0)} TND',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDarkMode ? AppColors.grey400 : AppColors.grey500,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    hotel.formattedPrice,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.accent,
                    ),
                  ),
                  Text(
                    ' /night',
                    style: TextStyle(
                      fontSize: 14,
                      color: isDarkMode ? AppColors.grey400 : AppColors.grey500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: AppGradientButton(
              text: 'Book Now',
              onPressed: () => _navigateToBooking(hotel),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoomTypeCard extends StatelessWidget {
  final RoomType roomType;
  final VoidCallback onSelect;

  const _RoomTypeCard({required this.roomType, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
          // Room Image
          SizedBox(
            height: 140,
            width: double.infinity,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppConstants.radiusMD),
              ),
              child: AppNetworkImage(
                imageUrl: roomType.images.isNotEmpty
                    ? roomType.images.first
                    : 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800',
                borderRadius: BorderRadius.zero,
              ),
            ),
          ),
          // Room Details
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  roomType.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildRoomInfo(
                      Icons.square_foot,
                      '${roomType.roomSize.toInt()} m²',
                      isDarkMode,
                    ),
                    const SizedBox(width: 16),
                    _buildRoomInfo(
                      Icons.person_outline,
                      'Max ${roomType.maxGuests} guests',
                      isDarkMode,
                    ),
                    const SizedBox(width: 16),
                    _buildRoomInfo(
                      Icons.bed_outlined,
                      '${roomType.bedCount} ${roomType.bedType}',
                      isDarkMode,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: roomType.amenities.take(4).map((amenity) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isDarkMode
                            ? AppColors.grey800
                            : AppColors.grey100,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        amenity,
                        style: TextStyle(
                          fontSize: 11,
                          color: isDarkMode
                              ? AppColors.grey300
                              : AppColors.grey700,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          roomType.formattedPrice,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.accent,
                          ),
                        ),
                        Text(
                          'per night',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDarkMode
                                ? AppColors.grey400
                                : AppColors.grey500,
                          ),
                        ),
                      ],
                    ),
                    AppButton(
                      text: 'Select',
                      isSmall: true,
                      onPressed: onSelect,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomInfo(IconData icon, String text, bool isDarkMode) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: isDarkMode ? AppColors.grey400 : AppColors.grey500,
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: isDarkMode ? AppColors.grey300 : AppColors.grey600,
          ),
        ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final Review review;

  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.cardDark : AppColors.grey50,
        borderRadius: BorderRadius.circular(AppConstants.radiusMD),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: review.userAvatar != null
                    ? NetworkImage(review.userAvatar!)
                    : null,
                child: review.userAvatar == null
                    ? Text(review.userName[0])
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.userName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${review.category.icon} ${review.category.displayName} • ${review.timeAgo}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.grey500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  review.rating.toStringAsFixed(1),
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            review.title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            review.content,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: AppColors.textSecondaryLight,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
