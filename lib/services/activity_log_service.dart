import 'package:chalo_chaly/database/database_helper.dart';
import 'package:chalo_chaly/models/activity_log_model.dart';
import 'package:uuid/uuid.dart';

class ActivityLogService {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final Uuid _uuid = const Uuid();

  /// Log an activity
  /// Returns the activity log ID if successful, null otherwise
  Future<String?> logActivity({
    required String userId,
    required String actionType,
    required String actionDetails,
    String? relatedId,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final activityLog = ActivityLog(
        id: _uuid.v4(),
        userId: userId,
        actionType: actionType,
        actionDetails: actionDetails,
        createdAt: DateTime.now(),
        relatedId: relatedId,
        metadata: metadata,
      );

      await _dbHelper.insertActivityLog(activityLog);
      return activityLog.id;
    } catch (e) {
      print('Error logging activity: $e');
      return null;
    }
  }

  /// Get all activities for a user
  /// Returns list of activity logs
  Future<List<ActivityLog>> getUserActivities({
    required String userId,
    int? limit,
  }) async {
    try {
      return await _dbHelper.getActivityLogsByUser(userId, limit: limit);
    } catch (e) {
      print('Error getting user activities: $e');
      return [];
    }
  }

  /// Get activities by type
  /// Returns filtered list of activity logs
  Future<List<ActivityLog>> getActivitiesByType({
    required String userId,
    required String actionType,
    int? limit,
  }) async {
    try {
      return await _dbHelper.getActivityLogsByType(userId, actionType, limit: limit);
    } catch (e) {
      print('Error getting activities by type: $e');
      return [];
    }
  }

  /// Get recent activities
  /// Returns list of recent activity logs
  Future<List<ActivityLog>> getRecentActivities({
    required String userId,
    int limit = 20,
  }) async {
    try {
      return await _dbHelper.getActivityLogsByUser(userId, limit: limit);
    } catch (e) {
      print('Error getting recent activities: $e');
      return [];
    }
  }

  /// Get activities by date range
  /// Returns filtered list of activity logs
  Future<List<ActivityLog>> getActivitiesByDateRange({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final allActivities = await _dbHelper.getActivityLogsByUser(userId);
      
      return allActivities.where((activity) {
        final createdAt = activity.createdAt;
        if (createdAt == null) return false;
        
        return createdAt.isAfter(startDate.subtract(const Duration(days: 1))) &&
               createdAt.isBefore(endDate.add(const Duration(days: 1)));
      }).toList();
    } catch (e) {
      print('Error getting activities by date range: $e');
      return [];
    }
  }

  /// Get activity count by type
  /// Returns map of action types and their counts
  Future<Map<String, int>> getActivityCountByType({
    required String userId,
  }) async {
    try {
      final activities = await _dbHelper.getActivityLogsByUser(userId);
      final countMap = <String, int>{};
      
      for (var activity in activities) {
        countMap[activity.actionType] = (countMap[activity.actionType] ?? 0) + 1;
      }
      
      return countMap;
    } catch (e) {
      print('Error getting activity count by type: $e');
      return {};
    }
  }

  /// Get total activity count
  /// Returns count of all activities
  Future<int> getTotalActivityCount({
    required String userId,
  }) async {
    try {
      final activities = await _dbHelper.getActivityLogsByUser(userId);
      return activities.length;
    } catch (e) {
      print('Error getting total activity count: $e');
      return 0;
    }
  }

  /// Search activities
  /// Returns filtered list of activity logs
  Future<List<ActivityLog>> searchActivities({
    required String userId,
    required String query,
  }) async {
    try {
      final activities = await _dbHelper.getActivityLogsByUser(userId);
      
      if (query.isEmpty) return activities;

      return activities.where((activity) {
        final actionType = activity.actionType.toLowerCase();
        final actionDetails = activity.actionDetails.toLowerCase();
        final searchQuery = query.toLowerCase();
        
        return actionType.contains(searchQuery) || 
               actionDetails.contains(searchQuery);
      }).toList();
    } catch (e) {
      print('Error searching activities: $e');
      return [];
    }
  }

  /// Get activities related to a specific entity
  /// Returns filtered list of activity logs
  Future<List<ActivityLog>> getActivitiesByRelatedId({
    required String relatedId,
  }) async {
    try {
      return await _dbHelper.getActivityLogsByRelatedId(relatedId);
    } catch (e) {
      print('Error getting activities by related ID: $e');
      return [];
    }
  }

  /// Delete old activities
  /// Returns number of deleted activities
  Future<int> deleteOldActivities({
    required String userId,
    required int daysToKeep,
  }) async {
    try {
      final cutoffDate = DateTime.now().subtract(Duration(days: daysToKeep));
      return await _dbHelper.deleteActivityLogsOlderThan(userId, cutoffDate);
    } catch (e) {
      print('Error deleting old activities: $e');
      return 0;
    }
  }

  /// Get activity statistics
  /// Returns map with activity statistics
  Future<Map<String, dynamic>> getActivityStatistics({
    required String userId,
  }) async {
    try {
      final activities = await _dbHelper.getActivityLogsByUser(userId);
      
      final today = DateTime.now();
      final todayStart = DateTime(today.year, today.month, today.day);
      final weekStart = today.subtract(Duration(days: today.weekday - 1));
      final monthStart = DateTime(today.year, today.month, 1);
      
      final todayActivities = activities.where((a) => 
        a.createdAt != null && a.createdAt!.isAfter(todayStart)
      ).length;
      
      final weekActivities = activities.where((a) => 
        a.createdAt != null && a.createdAt!.isAfter(weekStart)
      ).length;
      
      final monthActivities = activities.where((a) => 
        a.createdAt != null && a.createdAt!.isAfter(monthStart)
      ).length;
      
      return {
        'total': activities.length,
        'today': todayActivities,
        'this_week': weekActivities,
        'this_month': monthActivities,
      };
    } catch (e) {
      print('Error getting activity statistics: $e');
      return {
        'total': 0,
        'today': 0,
        'this_week': 0,
        'this_month': 0,
      };
    }
  }

  // Convenience methods for specific activity types

  Future<String?> logRidePosted({
    required String driverId,
    required String rideId,
    required String route,
  }) async {
    return await logActivity(
      userId: driverId,
      actionType: ActivityTypes.ridePosted,
      actionDetails: 'Posted ride: $route',
      relatedId: rideId,
    );
  }

  Future<String?> logRideCancelled({
    required String driverId,
    required String rideId,
    required String route,
    required String reason,
  }) async {
    return await logActivity(
      userId: driverId,
      actionType: ActivityTypes.rideCancelled,
      actionDetails: 'Cancelled ride: $route',
      relatedId: rideId,
      metadata: {'reason': reason},
    );
  }

  Future<String?> logBookingCreated({
    required String passengerId,
    required String bookingId,
    required String route,
  }) async {
    return await logActivity(
      userId: passengerId,
      actionType: ActivityTypes.bookingCreated,
      actionDetails: 'Created booking: $route',
      relatedId: bookingId,
    );
  }

  Future<String?> logBookingConfirmed({
    required String driverId,
    required String bookingId,
    required String route,
  }) async {
    return await logActivity(
      userId: driverId,
      actionType: ActivityTypes.bookingConfirmed,
      actionDetails: 'Confirmed booking: $route',
      relatedId: bookingId,
    );
  }

  Future<String?> logBookingCancelled({
    required String userId,
    required String bookingId,
    required String route,
    required String reason,
  }) async {
    return await logActivity(
      userId: userId,
      actionType: ActivityTypes.bookingCancelled,
      actionDetails: 'Cancelled booking: $route',
      relatedId: bookingId,
      metadata: {'reason': reason},
    );
  }

  Future<String?> logRatingSubmitted({
    required String reviewerId,
    required String ratingId,
    required String reviewedUserName,
    required int rating,
  }) async {
    return await logActivity(
      userId: reviewerId,
      actionType: ActivityTypes.ratingSubmitted,
      actionDetails: 'Rated $reviewedUserName: $rating stars',
      relatedId: ratingId,
      metadata: {'rating': rating},
    );
  }

  Future<String?> logUserBlocked({
    required String userId,
    required String blockedUserId,
    required String blockedUserName,
  }) async {
    return await logActivity(
      userId: userId,
      actionType: ActivityTypes.userBlocked,
      actionDetails: 'Blocked user: $blockedUserName',
      relatedId: blockedUserId,
    );
  }

  Future<String?> logUserUnblocked({
    required String userId,
    required String unblockedUserId,
    required String unblockedUserName,
  }) async {
    return await logActivity(
      userId: userId,
      actionType: ActivityTypes.userUnblocked,
      actionDetails: 'Unblocked user: $unblockedUserName',
      relatedId: unblockedUserId,
    );
  }

  Future<String?> logUserReported({
    required String reporterId,
    required String reportId,
    required String reportedUserName,
    required String reason,
  }) async {
    return await logActivity(
      userId: reporterId,
      actionType: ActivityTypes.userReported,
      actionDetails: 'Reported user: $reportedUserName',
      relatedId: reportId,
      metadata: {'reason': reason},
    );
  }

  Future<String?> logFavoriteAdded({
    required String userId,
    required String favoriteUserId,
    required String favoriteUserName,
  }) async {
    return await logActivity(
      userId: userId,
      actionType: ActivityTypes.favoriteAdded,
      actionDetails: 'Added to favorites: $favoriteUserName',
      relatedId: favoriteUserId,
    );
  }

  Future<String?> logFavoriteRemoved({
    required String userId,
    required String favoriteUserId,
    required String favoriteUserName,
  }) async {
    return await logActivity(
      userId: userId,
      actionType: ActivityTypes.favoriteRemoved,
      actionDetails: 'Removed from favorites: $favoriteUserName',
      relatedId: favoriteUserId,
    );
  }

  Future<String?> logTripStarted({
    required String userId,
    required String tripId,
    required String route,
  }) async {
    return await logActivity(
      userId: userId,
      actionType: ActivityTypes.tripStarted,
      actionDetails: 'Started trip: $route',
      relatedId: tripId,
    );
  }

  Future<String?> logTripCompleted({
    required String userId,
    required String tripId,
    required String route,
  }) async {
    return await logActivity(
      userId: userId,
      actionType: ActivityTypes.tripCompleted,
      actionDetails: 'Completed trip: $route',
      relatedId: tripId,
    );
  }
}
