import 'package:flutter/foundation.dart';
import 'package:chalo_chaly/services/ride_history_service.dart';
import 'package:chalo_chaly/models/ride_history_model.dart';

class RideHistoryProvider with ChangeNotifier {
  final RideHistoryService _rideHistoryService = RideHistoryService();

  List<RideHistory> _history = [];
  List<RideHistory> _completedTrips = [];
  List<RideHistory> _cancelledTrips = [];
  Map<String, int> _historyCount = {};
  bool _isLoading = false;
  String? _errorMessage;

  List<RideHistory> get history => _history;
  List<RideHistory> get completedTrips => _completedTrips;
  List<RideHistory> get cancelledTrips => _cancelledTrips;
  Map<String, int> get historyCount => _historyCount;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Load ride history for a user
  Future<void> loadHistory({
    required String userId,
    String? userType,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _history = await _rideHistoryService.getHistory(
        userId: userId,
        userType: userType,
      );
      
      _completedTrips = _history.where((h) => h.isCompleted).toList();
      _cancelledTrips = _history.where((h) => h.isCancelled).toList();
      
      _historyCount = await _rideHistoryService.getHistoryCount(
        userId: userId,
        userType: userType,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading history: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load driver history
  Future<void> loadDriverHistory(String driverId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _history = await _rideHistoryService.getDriverHistory(driverId: driverId);
      _completedTrips = _history.where((h) => h.isCompleted).toList();
      _cancelledTrips = _history.where((h) => h.isCancelled).toList();
      
      _historyCount = {
        'total': _history.length,
        'completed': _completedTrips.length,
        'cancelled': _cancelledTrips.length,
      };

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading driver history: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load passenger history
  Future<void> loadPassengerHistory(String passengerId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _history = await _rideHistoryService.getPassengerHistory(passengerId: passengerId);
      _completedTrips = _history.where((h) => h.isCompleted).toList();
      _cancelledTrips = _history.where((h) => h.isCancelled).toList();
      
      _historyCount = {
        'total': _history.length,
        'completed': _completedTrips.length,
        'cancelled': _cancelledTrips.length,
      };

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading passenger history: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Search history
  Future<List<RideHistory>> searchHistory({
    required String userId,
    required String query,
    String? userType,
  }) async {
    try {
      return await _rideHistoryService.searchHistory(
        userId: userId,
        query: query,
        userType: userType,
      );
    } catch (e) {
      _errorMessage = 'Error searching history: ${e.toString()}';
      notifyListeners();
      return [];
    }
  }

  /// Get history by date range
  Future<List<RideHistory>> getHistoryByDateRange({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
    String? userType,
  }) async {
    try {
      return await _rideHistoryService.getHistoryByDateRange(
        userId: userId,
        startDate: startDate,
        endDate: endDate,
        userType: userType,
      );
    } catch (e) {
      _errorMessage = 'Error getting history by date range: ${e.toString()}';
      notifyListeners();
      return [];
    }
  }

  /// Get unique routes
  Future<List<String>> getUniqueRoutes({
    required String userId,
    String? userType,
  }) async {
    try {
      return await _rideHistoryService.getUniqueRoutes(
        userId: userId,
        userType: userType,
      );
    } catch (e) {
      _errorMessage = 'Error getting unique routes: ${e.toString()}';
      notifyListeners();
      return [];
    }
  }

  /// Get history details by ID
  Future<RideHistory?> getHistoryById(String historyId) async {
    try {
      return await _rideHistoryService.getHistoryById(historyId: historyId);
    } catch (e) {
      _errorMessage = 'Error getting history details: ${e.toString()}';
      notifyListeners();
      return null;
    }
  }

  /// Get total passengers served (for drivers)
  Future<int> getTotalPassengersServed(String driverId) async {
    try {
      return await _rideHistoryService.getTotalPassengersServed(driverId: driverId);
    } catch (e) {
      return 0;
    }
  }

  /// Get previous drivers (for passengers)
  Future<List<String>> getPreviousDrivers(String passengerId) async {
    try {
      return await _rideHistoryService.getPreviousDrivers(passengerId: passengerId);
    } catch (e) {
      return [];
    }
  }

  /// Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
