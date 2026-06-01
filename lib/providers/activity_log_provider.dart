import 'package:flutter/foundation.dart';
import 'package:chalo_chaly/services/activity_log_service.dart';
import 'package:chalo_chaly/models/activity_log_model.dart';

class ActivityLogProvider with ChangeNotifier {
  final ActivityLogService _activityLogService = ActivityLogService();

  List<ActivityLog> _activities = [];
  Map<String, int> _activityCountByType = {};
  Map<String, dynamic> _activityStatistics = {};
  bool _isLoading = false;
  String? _errorMessage;

  List<ActivityLog> get activities => _activities;
  Map<String, int> get activityCountByType => _activityCountByType;
  Map<String, dynamic> get activityStatistics => _activityStatistics;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Load user activities
  Future<void> loadActivities({
    required String userId,
    int? limit,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _activities = await _activityLogService.getUserActivities(
        userId: userId,
        limit: limit,
      );

      _activityCountByType = await _activityLogService.getActivityCountByType(
        userId: userId,
      );

      _activityStatistics = await _activityLogService.getActivityStatistics(
        userId: userId,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading activities: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load recent activities
  Future<void> loadRecentActivities({
    required String userId,
    int limit = 20,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _activities = await _activityLogService.getRecentActivities(
        userId: userId,
        limit: limit,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading recent activities: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load activities by type
  Future<void> loadActivitiesByType({
    required String userId,
    required String actionType,
    int? limit,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _activities = await _activityLogService.getActivitiesByType(
        userId: userId,
        actionType: actionType,
        limit: limit,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading activities by type: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Search activities
  Future<List<ActivityLog>> searchActivities({
    required String userId,
    required String query,
  }) async {
    try {
      return await _activityLogService.searchActivities(
        userId: userId,
        query: query,
      );
    } catch (e) {
      _errorMessage = 'Error searching activities: ${e.toString()}';
      notifyListeners();
      return [];
    }
  }

  /// Get activities by date range
  Future<List<ActivityLog>> getActivitiesByDateRange({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      return await _activityLogService.getActivitiesByDateRange(
        userId: userId,
        startDate: startDate,
        endDate: endDate,
      );
    } catch (e) {
      _errorMessage = 'Error getting activities by date range: ${e.toString()}';
      notifyListeners();
      return [];
    }
  }

  /// Get activities by related ID
  Future<List<ActivityLog>> getActivitiesByRelatedId(String relatedId) async {
    try {
      return await _activityLogService.getActivitiesByRelatedId(
        relatedId: relatedId,
      );
    } catch (e) {
      _errorMessage = 'Error getting activities by related ID: ${e.toString()}';
      notifyListeners();
      return [];
    }
  }

  /// Delete old activities
  Future<int> deleteOldActivities({
    required String userId,
    required int daysToKeep,
  }) async {
    try {
      final count = await _activityLogService.deleteOldActivities(
        userId: userId,
        daysToKeep: daysToKeep,
      );

      if (count > 0) {
        await loadActivities(userId: userId);
      }

      return count;
    } catch (e) {
      _errorMessage = 'Error deleting old activities: ${e.toString()}';
      notifyListeners();
      return 0;
    }
  }

  /// Get total activity count
  Future<int> getTotalActivityCount(String userId) async {
    try {
      return await _activityLogService.getTotalActivityCount(userId: userId);
    } catch (e) {
      return 0;
    }
  }

  /// Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
