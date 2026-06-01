import 'package:flutter/foundation.dart';
import 'package:chalo_chaly/services/favorites_service.dart';
import 'package:chalo_chaly/models/favorite_user_model.dart';

class FavoritesProvider with ChangeNotifier {
  final FavoritesService _favoritesService = FavoritesService();

  List<FavoriteUser> _favorites = [];
  List<FavoriteUser> _favoriteDrivers = [];
  List<FavoriteUser> _favoritePassengers = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  List<FavoriteUser> get favorites => _favorites;
  List<FavoriteUser> get favoriteDrivers => _favoriteDrivers;
  List<FavoriteUser> get favoritePassengers => _favoritePassengers;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  /// Load all favorites for a user
  Future<void> loadFavorites(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _favorites = await _favoritesService.getFavorites(userId: userId);
      _favoriteDrivers = _favorites.where((f) => f.isDriver).toList();
      _favoritePassengers = _favorites.where((f) => f.isPassenger).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading favorites: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add a user to favorites
  Future<bool> addFavorite({
    required String userId,
    required String favoriteUserId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final favoriteId = await _favoritesService.addFavorite(
        userId: userId,
        favoriteUserId: favoriteUserId,
      );

      if (favoriteId != null) {
        _successMessage = 'Added to favorites';
        await loadFavorites(userId);
        return true;
      } else {
        _errorMessage = 'Failed to add favorite';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Remove a user from favorites
  Future<bool> removeFavorite({
    required String userId,
    required String favoriteUserId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final success = await _favoritesService.removeFavorite(
        userId: userId,
        favoriteUserId: favoriteUserId,
      );

      if (success) {
        _successMessage = 'Removed from favorites';
        await loadFavorites(userId);
        return true;
      } else {
        _errorMessage = 'Failed to remove favorite';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Toggle favorite status
  Future<bool> toggleFavorite({
    required String userId,
    required String favoriteUserId,
  }) async {
    try {
      final isFavorited = await _favoritesService.toggleFavorite(
        userId: userId,
        favoriteUserId: favoriteUserId,
      );

      if (isFavorited) {
        _successMessage = 'Added to favorites';
      } else {
        _successMessage = 'Removed from favorites';
      }

      await loadFavorites(userId);
      return isFavorited;
    } catch (e) {
      _errorMessage = 'Error: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Check if a user is favorited
  Future<bool> isFavorite({
    required String userId,
    required String favoriteUserId,
  }) async {
    try {
      return await _favoritesService.isFavorite(
        userId: userId,
        favoriteUserId: favoriteUserId,
      );
    } catch (e) {
      return false;
    }
  }

  /// Search favorites
  Future<List<FavoriteUser>> searchFavorites({
    required String userId,
    required String query,
  }) async {
    try {
      return await _favoritesService.searchFavorites(
        userId: userId,
        query: query,
      );
    } catch (e) {
      _errorMessage = 'Error searching favorites: ${e.toString()}';
      notifyListeners();
      return [];
    }
  }

  /// Clear messages
  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
