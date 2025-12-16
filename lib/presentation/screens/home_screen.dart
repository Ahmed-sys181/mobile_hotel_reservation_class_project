import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../providers/auth_provider.dart';
import '../providers/hotel_provider.dart';
import '../widgets/hotel_card.dart';
import '../widgets/common/shimmer_loading.dart';
import '../widgets/common/app_network_image.dart';
import 'hotel_details_screen.dart';
import 'main_navigation_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HotelProvider>().init();
    });
  }

  void _navigateToHotelDetails(String hotelId) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => HotelDetailsScreen(hotelId: hotelId)),
    );
  }

  void _navigateToExplore() {
    // Navigate to explore tab (index 1)
    MainNavigationScreen.navigateToTab(context, 1);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final hotelProvider = context.watch<HotelProvider>();
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => hotelProvider.init(),
          child: CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Greeting Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _getGreeting(),
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isDarkMode
                                      ? AppColors.textSecondaryDark
                                      : AppColors.textSecondaryLight,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                user?.name ?? 'Guest',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: isDarkMode
                                      ? AppColors.textPrimaryDark
                                      : AppColors.textPrimaryLight,
                                ),
                              ),
                            ],
                          ),
                          // Loyalty Points Badge
                          if (user != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.accent.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(
                                  AppConstants.radiusRound,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    user.tierIcon,
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${user.loyaltyPoints} pts',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.accent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ).animate().fadeIn().slideX(begin: -0.1),
                      const SizedBox(height: 24),
                      // Search Bar Preview
                      GestureDetector(
                        onTap: _navigateToExplore,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDarkMode
                                ? AppColors.cardDark
                                : AppColors.grey100,
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusMD,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(
                                  isDarkMode ? 0.2 : 0.05,
                                ),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.search,
                                color: isDarkMode
                                    ? AppColors.grey400
                                    : AppColors.grey500,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Where do you want to stay?',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: isDarkMode
                                      ? AppColors.grey400
                                      : AppColors.grey500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),
                    ],
                  ),
                ),
              ),

              // Popular Destinations Section
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeader(
                      'Popular Destinations',
                      onSeeAll: () {
                        MainNavigationScreen.navigateToTab(context, 1);
                      },
                    ),
                    SizedBox(
                      height: 120,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: hotelProvider.popularCities.length,
                        itemBuilder: (context, index) {
                          final city = hotelProvider.popularCities[index];
                          return _CityCard(
                            city: city,
                            onTap: () {
                              hotelProvider.setCity(city);
                              MainNavigationScreen.navigateToTab(context, 1);
                            },
                          );
                        },
                      ),
                    ).animate().fadeIn(delay: 200.ms),
                  ],
                ),
              ),

              // Featured Hotels Section
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    _buildSectionHeader(
                      'Featured Hotels',
                      onSeeAll: () {
                        MainNavigationScreen.navigateToTab(context, 1);
                      },
                    ),
                  ],
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 280,
                  child: hotelProvider.isLoading
                      ? ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: 3,
                          itemBuilder: (_, __) =>
                              const HotelCardHorizontalSkeleton(),
                        )
                      : ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: hotelProvider.featuredHotels.length,
                          itemBuilder: (context, index) {
                            final hotel = hotelProvider.featuredHotels[index];
                            return HotelCardHorizontal(
                              hotel: hotel,
                              isFavorite: hotelProvider.isFavorite(hotel.id),
                              onTap: () => _navigateToHotelDetails(hotel.id),
                              onFavoriteTap: () =>
                                  hotelProvider.toggleFavorite(hotel.id),
                            );
                          },
                        ).animate().fadeIn(delay: 300.ms),
                ),
              ),

              // Deals of the Day Section
              if (hotelProvider.dealsOfTheDay.isNotEmpty)
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),
                      _buildSectionHeader(
                        'Deals of the Day 🔥',
                        onSeeAll: () {
                          MainNavigationScreen.navigateToTab(context, 1);
                        },
                      ),
                    ],
                  ),
                ),
              if (hotelProvider.dealsOfTheDay.isNotEmpty)
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final hotel = hotelProvider.dealsOfTheDay[index];
                      return HotelCard(
                            hotel: hotel,
                            isFavorite: hotelProvider.isFavorite(hotel.id),
                            onTap: () => _navigateToHotelDetails(hotel.id),
                            onFavoriteTap: () =>
                                hotelProvider.toggleFavorite(hotel.id),
                          )
                          .animate()
                          .fadeIn(delay: (400 + index * 100).ms)
                          .slideX(begin: 0.1);
                    },
                    childCount: hotelProvider.dealsOfTheDay.length.clamp(0, 3),
                  ),
                ),

              // Bottom Padding
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, {VoidCallback? onSeeAll}) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDarkMode
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ),
          if (onSeeAll != null)
            TextButton(onPressed: onSeeAll, child: const Text('See All')),
        ],
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning 🌅';
    if (hour < 17) return 'Good Afternoon ☀️';
    return 'Good Evening 🌙';
  }
}

class _CityCard extends StatelessWidget {
  final String city;
  final VoidCallback onTap;

  const _CityCard({required this.city, required this.onTap});

  static const Map<String, String> _cityImages = {
    'Paris':
        'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=400',
    'Tokyo':
        'https://images.unsplash.com/photo-1540959733332-eab4deabeeaf?w=400',
    'New York':
        'https://images.unsplash.com/photo-1496442226666-8d4d0e62e6e9?w=400',
    'Dubai':
        'https://images.unsplash.com/photo-1512453979798-5ea266f8880c?w=400',
    'London':
        'https://images.unsplash.com/photo-1513635269975-59663e0ac1ad?w=400',
    'Bali':
        'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=400',
    'Maldives':
        'https://images.unsplash.com/photo-1514282401047-d79a71a590e8?w=400',
    'Singapore':
        'https://images.unsplash.com/photo-1525625293386-3f8f99389edd?w=400',
  };

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipOval(
                child: AppNetworkImage(
                  imageUrl:
                      _cityImages[city] ??
                      'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=400',
                  borderRadius: BorderRadius.circular(40),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              city,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDarkMode
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
