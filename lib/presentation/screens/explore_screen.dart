import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/hotel_model.dart';
import '../../data/services/hotel_service.dart';
import '../providers/hotel_provider.dart';
import '../widgets/hotel_card.dart';
import '../widgets/common/shimmer_loading.dart';
import '../widgets/common/app_text_field.dart';
import 'hotel_details_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _FilterBottomSheet(),
    );
  }

  void _navigateToHotelDetails(String hotelId) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => HotelDetailsScreen(hotelId: hotelId)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hotelProvider = context.watch<HotelProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Hotels'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: AppSearchField(
              controller: _searchController,
              hint: 'Search hotels, cities...',
              onChanged: (query) {
                hotelProvider.setSearchQuery(query);
              },
              onClear: () {
                hotelProvider.setSearchQuery('');
              },
              onFilterTap: _showFilterBottomSheet,
            ),
          ),
          // Active Filters
          if (hotelProvider.hasActiveFilters)
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  if (hotelProvider.selectedCity != null)
                    _FilterChip(
                      label: hotelProvider.selectedCity!,
                      onRemove: () => hotelProvider.setCity(null),
                    ),
                  if (hotelProvider.selectedCategory != null)
                    _FilterChip(
                      label: hotelProvider.selectedCategory!.displayName,
                      onRemove: () => hotelProvider.setCategory(null),
                    ),
                  if (hotelProvider.minRating != null)
                    _FilterChip(
                      label: '${hotelProvider.minRating}+ stars',
                      onRemove: () => hotelProvider.setMinRating(null),
                    ),
                  if (hotelProvider.minPrice != null ||
                      hotelProvider.maxPrice != null)
                    _FilterChip(
                      label:
                          '${hotelProvider.minPrice?.toInt() ?? 0} TND - ${hotelProvider.maxPrice?.toInt() ?? '∞'} TND',
                      onRemove: () => hotelProvider.setPriceRange(null, null),
                    ),
                  TextButton(
                    onPressed: () => hotelProvider.clearFilters(),
                    child: const Text('Clear all'),
                  ),
                ],
              ),
            ),
          // Sort Options
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${hotelProvider.hotels.length} hotels found',
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
                ),
                PopupMenuButton<SortOption>(
                  onSelected: (option) {
                    hotelProvider.setSortOption(option);
                  },
                  itemBuilder: (context) => SortOption.values.map((option) {
                    return PopupMenuItem(
                      value: option,
                      child: Row(
                        children: [
                          if (hotelProvider.sortOption == option)
                            const Icon(
                              Icons.check,
                              size: 18,
                              color: AppColors.primary,
                            )
                          else
                            const SizedBox(width: 18),
                          const SizedBox(width: 8),
                          Text(option.displayName),
                        ],
                      ),
                    );
                  }).toList(),
                  child: Row(
                    children: [
                      Text(
                        hotelProvider.sortOption.displayName,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Icon(
                        Icons.keyboard_arrow_down,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Hotel List
          Expanded(
            child: hotelProvider.isLoading
                ? ListView.builder(
                    itemCount: 5,
                    itemBuilder: (_, __) => const HotelCardSkeleton(),
                  )
                : hotelProvider.hotels.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    itemCount: hotelProvider.hotels.length,
                    itemBuilder: (context, index) {
                      final hotel = hotelProvider.hotels[index];
                      return HotelCard(
                        hotel: hotel,
                        isFavorite: hotelProvider.isFavorite(hotel.id),
                        onTap: () => _navigateToHotelDetails(hotel.id),
                        onFavoriteTap: () =>
                            hotelProvider.toggleFavorite(hotel.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 80,
            color: isDarkMode ? AppColors.grey600 : AppColors.grey400,
          ),
          const SizedBox(height: 16),
          Text(
            'No hotels found',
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
            'Try adjusting your filters',
            style: TextStyle(fontSize: 14, color: AppColors.grey500),
          ),
          const SizedBox(height: 24),
          TextButton(
            onPressed: () {
              _searchController.clear();
              context.read<HotelProvider>().clearFilters();
            },
            child: const Text('Clear Filters'),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;

  const _FilterChip({required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusRound),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.close, size: 16, color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}

class _FilterBottomSheet extends StatefulWidget {
  const _FilterBottomSheet();

  @override
  State<_FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<_FilterBottomSheet> {
  RangeValues _priceRange = const RangeValues(0, 1000);
  double _minRating = 0;
  HotelCategory? _selectedCategory;
  final List<String> _selectedAmenities = [];

  @override
  void initState() {
    super.initState();
    final provider = context.read<HotelProvider>();
    _priceRange = RangeValues(
      provider.minPrice ?? 0,
      provider.maxPrice ?? 1000,
    );
    _minRating = provider.minRating ?? 0;
    _selectedCategory = provider.selectedCategory;
    _selectedAmenities.addAll(provider.selectedAmenities);
  }

  void _applyFilters() {
    final provider = context.read<HotelProvider>();
    provider.setPriceRange(_priceRange.start, _priceRange.end);
    provider.setMinRating(_minRating > 0 ? _minRating : null);
    provider.setCategory(_selectedCategory);
    provider.setAmenities(_selectedAmenities);
    Navigator.of(context).pop();
  }

  void _resetFilters() {
    setState(() {
      _priceRange = const RangeValues(0, 1000);
      _minRating = 0;
      _selectedCategory = null;
      _selectedAmenities.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<HotelProvider>();
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.surfaceDark : AppColors.white,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppConstants.radiusXL),
        ),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: isDarkMode ? AppColors.grey600 : AppColors.grey300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filters',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
                TextButton(
                  onPressed: _resetFilters,
                  child: const Text('Reset'),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: isDarkMode ? AppColors.grey700 : AppColors.grey200,
          ),
          // Filter Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Price Range
                  Text(
                    'Price Range',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 16),
                  RangeSlider(
                    values: _priceRange,
                    min: 0,
                    max: 2000,
                    divisions: 40,
                    labels: RangeLabels(
                      '${_priceRange.start.toInt()} TND',
                      '${_priceRange.end.toInt()} TND',
                    ),
                    onChanged: (values) {
                      setState(() {
                        _priceRange = values;
                      });
                    },
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_priceRange.start.toInt()} TND/night',
                        style: TextStyle(
                          color: isDarkMode
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                      ),
                      Text(
                        '${_priceRange.end.toInt()} TND/night',
                        style: TextStyle(
                          color: isDarkMode
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Rating
                  Text(
                    'Minimum Rating',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    children: [0.0, 3.0, 3.5, 4.0, 4.5].map((rating) {
                      final isSelected = _minRating == rating;
                      return ChoiceChip(
                        label: Text(rating == 0 ? 'Any' : '$rating+'),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _minRating = selected ? rating : 0;
                          });
                        },
                        selectedColor: AppColors.primary.withOpacity(0.2),
                        labelStyle: TextStyle(
                          color: isSelected
                              ? AppColors.primary
                              : (isDarkMode
                                    ? AppColors.textPrimaryDark
                                    : AppColors.textPrimaryLight),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  // Property Type
                  Text(
                    'Property Type',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: HotelCategory.values.map((category) {
                      final isSelected = _selectedCategory == category;
                      return ChoiceChip(
                        label: Text('${category.icon} ${category.displayName}'),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedCategory = selected ? category : null;
                          });
                        },
                        selectedColor: AppColors.primary.withOpacity(0.2),
                        labelStyle: TextStyle(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textPrimaryLight,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  // Amenities
                  Text(
                    'Amenities',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: provider.allAmenities.map((amenity) {
                      final isSelected = _selectedAmenities.contains(amenity);
                      return FilterChip(
                        label: Text(amenity),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedAmenities.add(amenity);
                            } else {
                              _selectedAmenities.remove(amenity);
                            }
                          });
                        },
                        selectedColor: AppColors.primary.withOpacity(0.2),
                        checkmarkColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: isSelected
                              ? AppColors.primary
                              : (isDarkMode
                                    ? AppColors.textPrimaryDark
                                    : AppColors.textPrimaryLight),
                          fontSize: 13,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          // Apply Button
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDarkMode ? AppColors.surfaceDark : AppColors.white,
              border: Border(
                top: BorderSide(
                  color: isDarkMode ? AppColors.grey700 : AppColors.grey200,
                ),
              ),
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _applyFilters,
                child: const Text('Apply Filters'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
