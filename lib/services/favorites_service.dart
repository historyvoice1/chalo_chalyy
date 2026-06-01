import 'package:chalo_chaly/database/database_helper.dart';
import 'package:chalo_chaly/models/favorite_user_model.dart';
import 'package:chalo_chaly/models/user_model.dart';
import 'package:chalo_chaly/models/activity_log_model.dart';
import 'package:uuid/uuid.dart';

class FavoritesService {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final Uuid _uuid = const Uuid();

  /// Add a user to favorites
  /// Returns the favorite ID if successful, null otherwise
  Future<String?> addFavorite({
    required String userId,
    required String favoriteUserId,
  }) async {
    try {
      // Check if already favorited
      final exists = await isFavorite(
        userId: userId,
        favoriteUserId: favoriteUserId,
      );

      if (exists) {
        throw Exception('User is already in favorites');
      }

      // Check if user is trying to favorite themselves
      if (userId == favoriteUserId) {
        throw Exception('Cannot favorite yourself');
      }

      // Check if user is blocked
      final isBlocked = await _dbHelper.isUserBlocked(userId, favoriteUserId);
      if (isBlocked) {
        throw Exception('Cannot favorite a blocked user');
      }

      // Get favorite user details
      final favoriteUser = await _dbHelper.getUserById(favoriteUserId);
      if (favoriteUser == null) {
        throw Exception('User not found');
      }

      // Create favorite
      final favorite = FavoriteUser(
        id: _uuid.v4(),
        userId: userId,
        favoriteUserId: favoriteUserId,
        createdAt: DateTime.now(),
        favoriteUserName: favoriteUser.fullName,
        favoriteUserMobile: favoriteUser.mobileNumber,
        favoriteUserType: favoriteUser.userType,
        favoriteUserRating: favoriteUser.rating,
        favoriteUserPhoto: favoriteUser.profileImage,
      );

      await _dbHelper.insertFavorite(favorite);

      // Log activity
      await _logActivity(
        userId: userId,
        actionType: ActivityTypes.favoriteAdded,
        actionDetails: 'Added ${favoriteUser.fullName} to favorites',
        relatedId: favoriteUserId,
      );

      return favorite.id;
    } catch (e) {
      print('Error adding favorite: $e');
      return null;
    }
  }

  /// Remove a user from favorites
  /// Returns true if successful, false otherwise
  Future<bool> removeFavorite({
    required String userId,
    required String favoriteUserId,
  }) async {
    try {
      final result = await _dbHelper.deleteFavorite(userId, favoriteUserId);
      
      if (result > 0) {
        // Get favorite user details for logging
        final favoriteUser = await _dbHelper.getUserById(favoriteUserId);
        
        // Log activity
        await _logActivity(
          userId: userId,
          actionType: ActivityTypes.favoriteRemoved,
          actionDetails: 'Removed ${favoriteUser?.fullName ?? 'user'} from favorites',
          relatedId: favoriteUserId,
        );
      }

      return result > 0;
    } catch (e) {
      print('Error removing favorite: $e');
      return false;
    }
  }

  /// Check if a user is favorited
  /// Returns true if favorited, false otherwise
  Future<bool> isFavorite({
    required String userId,
    required String favoriteUserId,
  }) async {
    try {
      return await _dbHelper.isFavorite(userId, favoriteUserId);
    } catch (e) {
      print('Error checking favorite: $e');
      return false;
    }
  }

  /// Get all favorites for a user
  /// Returns list of favorite users
  Future<List<FavoriteUser>> getFavorites({
    required String userId,
  }) async {
    try {
      return await _dbHelper.getFavoritesByUser(userId);
    } catch (e) {
      print('Error getting favorites: $e');
      return [];
    }
  }

  /// Get favorite drivers for a passenger
  /// Returns list of favorite drivers
  Future<List<FavoriteUser>> getFavoriteDrivers({
    required String passengerId,
  }) async {
    try {
      final favorites = await _dbHelper.getFavoritesByUser(passengerId);
      return favorites.where((f) => f.isDriver).toList();
    } catch (e) {
      print('Error getting favorite drivers: $e');
      return [];
    }
  }

  /// Get favorite passengers for a driver
  /// Returns list of favorite passengers
  Future<List<FavoriteUser>> getFavoritePassengers({
    required String driverId,
  }) async {
    try {
      final favorites = await _dbHelper.getFavoritesByUser(driverId);
      return favorites.where((f) => f.isPassenger).toList();
    } catch (e) {
      print('Error getting favorite passengers: $e');
      return [];
    }
  }

  /// Get count of favorites for a user
  /// Returns the count
  Future<int> getFavoritesCount({
    required String userId,
  }) async {
    try {
      final favorites = await _dbHelper.getFavoritesByUser(userId);
      return favorites.length;
    } catch (e) {
      print('Error getting favorites count: $e');
      return 0;
    }
  }

  /// Get users who favorited this user
  /// Returns list of users who favorited this user
  Future<List<FavoriteUser>> getUsersWhoFavorited({
    required String userId,
  }) async {
    try {
      return await _dbHelper.getUsersWhoFavorited(userId);
    } catch (e) {
      print('Error getting users who favorited: $e');
      return [];
    }
  }

  /// Toggle favorite status
  /// Returns true if added, false if removed
  Future<bool> toggleFavorite({
    required String userId,
    required String favoriteUserId,
  }) async {
    try {
      final exists = await isFavorite(
        userId: userId,
        favoriteUserId: favoriteUserId,
      );

      if (exists) {
        await removeFavorite(
          userId: userId,
          favoriteUserId: favoriteUserId,
        );
        return false;
      } else {
        await addFavorite(
          userId: userId,
          favoriteUserId: favoriteUserId,
        );
        return true;
      }
    } catch (e) {
      print('Error toggling favorite: $e');
      return false;
    }
  }

  /// Get favorite user details with updated information
  /// Returns updated favorite user
  Future<FavoriteUser?> getFavoriteWithUpdatedInfo({
    required String userId,
    required String favoriteUserId,
  }) async {
    try {
      final favorite = await _dbHelper.getFavorite(userId, favoriteUserId);
      if (favorite == null) return null;

      // Get updated user information
      final user = await _dbHelper.getUserById(favoriteUserId);
      if (user == null) return favorite;

      // Return favorite with updated info
      return favorite.copyWith(
        favoriteUserName: user.fullName,
        favoriteUserMobile: user.mobileNumber,
        favoriteUserRating: user.rating,
        favoriteUserPhoto: user.profileImage,
      );
    } catch (e) {
      print('Error getting favorite with updated info: $e');
      return null;
    }
  }

  /// Search favorites by name
  /// Returns filtered list of favorites
  Future<List<FavoriteUser>> searchFavorites({
    required String userId,
    required String query,
  }) async {
    try {
      final favorites = await _dbHelper.getFavoritesByUser(userId);
      
      if (query.isEmpty) return favorites;

      return favorites.where((f) {
        final name = f.favoriteUserName?.toLowerCase() ?? '';
        final mobile = f.favoriteUserMobile?.toLowerCase() ?? '';
        final searchQuery = query.toLowerCase();
        
        return name.contains(searchQuery) || mobile.contains(searchQuery);
      }).toList();
    } catch (e) {
      print('Error searching favorites: $e');
      return [];
    }
  }

  /// Log activity
  Future<void> _logActivity({
    required String userId,
    required String actionType,
    required String actionDetails,
    String? relatedId,
  }) async {
    final activityLog = ActivityLog(
      id: _uuid.v4(),
      userId: userId,
      actionType: actionType,
      actionDetails: actionDetails,
      createdAt: DateTime.now(),
      relatedId: relatedId,
    );
    await _dbHelper.insertActivityLog(activityLog);
  }
}
