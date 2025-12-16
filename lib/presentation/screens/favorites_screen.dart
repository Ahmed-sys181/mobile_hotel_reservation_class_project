import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../providers/hotel_provider.dart';
import '../widgets/hotel_card.dart';
import 'hotel_details_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HotelProvider>().loadFavorites();
    });
  }

  void _navigateToHotelDetails(String hotelId) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => HotelDetailsScreen(hotelId: hotelId)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hotelProvider = context.watch<HotelProvider>();
    final favorites = hotelProvider.favorites;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
        automaticallyImplyLeading: false,
        actions: [
          if (favorites.isNotEmpty)
            TextButton(
              onPressed: () {
                // Clear all favorites
              },
              child: const Text('Clear All'),
            ),
        ],
      ),
      body: favorites.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 100),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final hotel = favorites[index];
                return Dismissible(
                  key: Key(hotel.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    color: AppColors.error,
                    child: const Icon(
                      Icons.delete_outline,
                      color: AppColors.white,
                      size: 28,
                    ),
                  ),
                  onDismissed: (_) {
                    hotelProvider.toggleFavorite(hotel.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${hotel.name} removed from favorites'),
                        action: SnackBarAction(
                          label: 'Undo',
                          onPressed: () =>
                              hotelProvider.toggleFavorite(hotel.id),
                        ),
                      ),
                    );
                  },
                  child: HotelCard(
                    hotel: hotel,
                    isFavorite: true,
                    onTap: () => _navigateToHotelDetails(hotel.id),
                    onFavoriteTap: () => hotelProvider.toggleFavorite(hotel.id),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.grey100,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite_outline,
              size: 64,
              color: AppColors.grey400,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'No favorites yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              'Start exploring and save your favorite hotels for quick access later',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondaryLight,
              ),
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () {
              // Navigate to explore
            },
            icon: const Icon(Icons.search),
            label: const Text('Explore Hotels'),
          ),
        ],
      ),
    );
  }
}
