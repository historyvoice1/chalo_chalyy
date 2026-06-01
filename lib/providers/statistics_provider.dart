import 'package:flutter/foundation.dart';
import 'package:chalo_chaly/services/statistics_service.dart';
import 'package:chalo_chaly/models/driver_statistics_model.dart';
import 'package:chalo_chaly/models/passenger_statistics_model.dart';

class StatisticsProvider with ChangeNotifier {
  final StatisticsService _statisticsService = StatisticsService();

  DriverStatistics? _driverStats;
  PassengerStatistics? _passengerStats;
  int _totalEarnings = 0;
  int _monthlyEarnings = 0;
  int _weeklyEarnings = 0;
  bool _isLoading = false;
  String? _errorMessage;

  DriverStatistics? get driverStats => _driverStats;
  PassengerStatistics? get passengerStats => _passengerStats;
  int get totalEarnings => _totalEarnings;
  int get monthlyEarnings => _monthlyEarnings;
  int get weeklyEarnings => _weeklyEarnings;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Load driver statistics
  Future<void> loadDriverStats(String driverId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _driverStats = await _statisticsService.getDriverStats(driverId: driverId);
      
      if (_driverStats == null) {
        await _statisticsService.initializeDriverStatistics(driverId: driverId);
        _driverStats = await _statisticsService.getDriverStats(driverId: driverId);
      }

      // Load earnings
      _totalEarnings = await _statisticsService.calculateEarnings(driverId: driverId);
      _monthlyEarnings = await _statisticsService.calculateMonthlyEarnings(driverId: driverId);
      _weeklyEarnings = await _statisticsService.calculateWeeklyEarnings(driverId: driverId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading driver statistics: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load passenger statistics
  Future<void> loadPassengerStats(String passengerId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _passengerStats = await _statisticsService.getPassengerStats(passengerId: passengerId);
      
      if (_passengerStats == null) {
        await _statisticsService.initializePassengerStatistics(passengerId: passengerId);
        _passengerStats = await _statisticsService.getPassengerStats(passengerId: passengerId);
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading passenger statistics: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update driver stats on trip completion
  Future<bool> updateDriverStatsOnTripComplete({
    required String driverId,
    required int seatsBooked,
    required int fareAmount,
    double? rating,
  }) async {
    try {
      final success = await _statisticsService.updateDriverStatsOnTripComplete(
        driverId: driverId,
        seatsBooked: seatsBooked,
        fareAmount: fareAmount,
        rating: rating,
      );

      if (success) {
        await loadDriverStats(driverId);
      }

      return success;
    } catch (e) {
      _errorMessage = 'Error updating driver stats: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Update driver stats on trip cancellation
  Future<bool> updateDriverStatsOnTripCancel(String driverId) async {
    try {
      final success = await _statisticsService.updateDriverStatsOnTripCancel(
        driverId: driverId,
      );

      if (success) {
        await loadDriverStats(driverId);
      }

      return success;
    } catch (e) {
      _errorMessage = 'Error updating driver stats: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Update passenger stats on trip completion
  Future<bool> updatePassengerStatsOnTripComplete({
    required String passengerId,
    double? rating,
  }) async {
    try {
      final success = await _statisticsService.updatePassengerStatsOnTripComplete(
        passengerId: passengerId,
        rating: rating,
      );

      if (success) {
        await loadPassengerStats(passengerId);
      }

      return success;
    } catch (e) {
      _errorMessage = 'Error updating passenger stats: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Update passenger stats on trip cancellation
  Future<bool> updatePassengerStatsOnTripCancel(String passengerId) async {
    try {
      final success = await _statisticsService.updatePassengerStatsOnTripCancel(
        passengerId: passengerId,
      );

      if (success) {
        await loadPassengerStats(passengerId);
      }

      return success;
    } catch (e) {
      _errorMessage = 'Error updating passenger stats: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Calculate earnings for a period
  Future<int> calculateEarnings({
    required String driverId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      return await _statisticsService.calculateEarnings(
        driverId: driverId,
        startDate: startDate,
        endDate: endDate,
      );
    } catch (e) {
      return 0;
    }
  }

  /// Recalculate statistics from history
  Future<bool> recalculateStatistics({
    required String userId,
    required String userType,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final success = await _statisticsService.recalculateStatistics(
        userId: userId,
        userType: userType,
      );

      if (success) {
        if (userType == 'driver') {
          await loadDriverStats(userId);
        } else {
          await loadPassengerStats(userId);
        }
      }

      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _errorMessage = 'Error recalculating statistics: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Backward compatibility methods for old screens
  Future<void> loadStatistics(String userId) async {
    // Try to load as driver first, then passenger
    await loadDriverStats(userId);
    if (_driverStats == null) {
      await loadPassengerStats(userId);
    }
  }

  int get activePosts => 0; // Deprecated - use ride provider instead
  int get completedTrips => _driverStats?.completedTrips ?? _passengerStats?.completedTrips ?? 0;
  double get averageRating => _driverStats?.averageRating ?? _passengerStats?.averageRating ?? 0.0;
}
