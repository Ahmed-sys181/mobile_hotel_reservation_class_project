import 'package:flutter/material.dart';
import '../../data/models/hotel_model.dart';
import '../../data/models/review_model.dart';
import '../../data/services/hotel_service.dart';

class HotelProvider extends ChangeNotifier {
  final HotelService _hotelService = HotelService();

  List<Hotel> _hotels = [];
  List<Hotel> _featuredHotels = [];
  List<Hotel> _dealsOfTheDay = [];
  List<Hotel> _favorites = [];
  List<String> _popularCities = [];
  List<String> _allAmenities = [];
  Hotel? _selectedHotel;
  List<Review> _hotelReviews = [];
  HotelRatingSummary? _ratingSummary;

  bool _isLoading = false;
  bool _isLoadingDetails = false;
  String? _errorMessage;

  // Filters
  String _searchQuery = '';
  String? _selectedCity;
  HotelCategory? _selectedCategory;
  double? _minPrice;
  double? _maxPrice;
  double? _minRating;
  List<String> _selectedAmenities = [];
  SortOption _sortOption = SortOption.recommended;

  // Getters
  List<Hotel> get hotels => _hotels;
  List<Hotel> get featuredHotels => _featuredHotels;
  List<Hotel> get dealsOfTheDay => _dealsOfTheDay;
  List<Hotel> get favorites => _favorites;
  List<String> get popularCities => _popularCities;
  List<String> get allAmenities => _allAmenities;
  Hotel? get selectedHotel => _selectedHotel;
  List<Review> get hotelReviews => _hotelReviews;
  HotelRatingSummary? get ratingSummary => _ratingSummary;
  bool get isLoading => _isLoading;
  bool get isLoadingDetails => _isLoadingDetails;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String? get selectedCity => _selectedCity;
  HotelCategory? get selectedCategory => _selectedCategory;
  double? get minPrice => _minPrice;
  double? get maxPrice => _maxPrice;
  double? get minRating => _minRating;
  List<String> get selectedAmenities => _selectedAmenities;
  SortOption get sortOption => _sortOption;
  Set<String> get favoriteIds => _hotelService.favoriteIds;

  bool get hasActiveFilters =>
      _selectedCity != null ||
      _selectedCategory != null ||
      _minPrice != null ||
      _maxPrice != null ||
      _minRating != null ||
      _selectedAmenities.isNotEmpty;

  Future<void> init() async {
    await Future.wait([
      loadHotels(),
      loadFeaturedHotels(),
      loadDealsOfTheDay(),
      loadPopularCities(),
      loadAllAmenities(),
    ]);
  }

  Future<void> loadHotels() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _hotels = await _hotelService.getHotels(
        searchQuery: _searchQuery.isEmpty ? null : _searchQuery,
        city: _selectedCity,
        category: _selectedCategory,
        minPrice: _minPrice,
        maxPrice: _maxPrice,
        minRating: _minRating,
        amenities: _selectedAmenities.isEmpty ? null : _selectedAmenities,
        sortBy: _sortOption,
      );
    } catch (e) {
      _errorMessage = 'Failed to load hotels';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadFeaturedHotels() async {
    try {
      _featuredHotels = await _hotelService.getFeaturedHotels();
      notifyListeners();
    } catch (e) {
      // Silent fail for featured hotels
    }
  }

  Future<void> loadDealsOfTheDay() async {
    try {
      _dealsOfTheDay = await _hotelService.getDealsOfTheDay();
      notifyListeners();
    } catch (e) {
      // Silent fail for deals
    }
  }

  Future<void> loadPopularCities() async {
    try {
      _popularCities = await _hotelService.getPopularCities();
      notifyListeners();
    } catch (e) {
      // Silent fail
    }
  }

  Future<void> loadAllAmenities() async {
    try {
      _allAmenities = await _hotelService.getAllAmenities();
      notifyListeners();
    } catch (e) {
      // Silent fail
    }
  }

  Future<void> loadHotelDetails(String hotelId) async {
    _isLoadingDetails = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedHotel = await _hotelService.getHotelById(hotelId);
      if (_selectedHotel != null) {
        _hotelReviews = await _hotelService.getHotelReviews(hotelId);
        _ratingSummary = await _hotelService.getHotelRatingSummary(hotelId);
      }
    } catch (e) {
      _errorMessage = 'Failed to load hotel details';
    }

    _isLoadingDetails = false;
    notifyListeners();
  }

  void clearSelectedHotel() {
    _selectedHotel = null;
    _hotelReviews = [];
    _ratingSummary = null;
    notifyListeners();
  }

  // Search & Filter
  void setSearchQuery(String query) {
    _searchQuery = query;
    loadHotels();
  }

  void setCity(String? city) {
    _selectedCity = city;
    loadHotels();
  }

  void setCategory(HotelCategory? category) {
    _selectedCategory = category;
    loadHotels();
  }

  void setPriceRange(double? min, double? max) {
    _minPrice = min;
    _maxPrice = max;
    loadHotels();
  }

  void setMinRating(double? rating) {
    _minRating = rating;
    loadHotels();
  }

  void setAmenities(List<String> amenities) {
    _selectedAmenities = amenities;
    loadHotels();
  }

  void toggleAmenity(String amenity) {
    if (_selectedAmenities.contains(amenity)) {
      _selectedAmenities.remove(amenity);
    } else {
      _selectedAmenities.add(amenity);
    }
    loadHotels();
  }

  void setSortOption(SortOption option) {
    _sortOption = option;
    loadHotels();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCity = null;
    _selectedCategory = null;
    _minPrice = null;
    _maxPrice = null;
    _minRating = null;
    _selectedAmenities = [];
    _sortOption = SortOption.recommended;
    loadHotels();
  }

  // Favorites
  Future<void> toggleFavorite(String hotelId) async {
    await _hotelService.toggleFavorite(hotelId);
    notifyListeners();
    await loadFavorites();
  }

  bool isFavorite(String hotelId) {
    return _hotelService.isFavorite(hotelId);
  }

  Future<void> loadFavorites() async {
    try {
      _favorites = await _hotelService.getFavorites();
      notifyListeners();
    } catch (e) {
      // Silent fail
    }
  }
}
