import 'package:chalo_chaly/database/database_helper.dart';
import 'package:chalo_chaly/models/driver_statistics_model.dart';
import 'package:chalo_chaly/models/passenger_statistics_model.dart';
import 'package:chalo_chaly/models/ride_history_model.dart';
import 'package:chalo_chaly/models/user_model.dart';
import 'package:uuid/uuid.dart';

class StatisticsService {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final Uuid _uuid = const Uuid();

  /// Initialize driver statistics
  /// Returns the statistics ID if successful, null otherwise
  Future<String?> initializeDriverStatistics({
    required String driverId,
  }) async {
    try {
      // Check if statistics already exist
      final existing = await _dbHelper.getDriverStatistics(driverId);
      if (existing != null) {
        return existing.id;
      }

      // Create new statistics
      final statistics = DriverStatistics(
        id: _uuid.v4(),
        driverId: driverId,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _dbHelper.insertDriverStatistics(statistics);
      return statistics.id;
    } catch (e) {
      print('Error initializing driver statistics: $e');
      return null;
    }
  }

  /// Initialize passenger statistics
  /// Returns the statistics ID if successful, null otherwise
  Future<String?> initializePassengerStatistics({
    required String passengerId,
  }) async {
    try {
      // Check if statistics already exist
      final existing = await _dbHelper.getPassengerStatistics(passengerId);
      if (existing != null) {
        return existing.id;
      }

      // Get user join date
      final user = await _dbHelper.getUserById(passengerId);
      
      // Create new statistics
      final statistics = PassengerStatistics(
        id: _uuid.v4(),
        passengerId: passengerId,
        joinedDate: user?.createdAt,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _dbHelper.insertPassengerStatistics(statistics);
      return statistics.id;
    } catch (e) {
      print('Error initializing passenger statistics: $e');
      return null;
    }
  }

  /// Update driver statistics after trip completion
  /// Returns true if successful, false otherwise
  Future<bool> updateDriverStatsOnTripComplete({
    required String driverId,
    required int seatsBooked,
    required int fareAmount,
    required double? rating,
  }) async {
    try {
      // Get or create statistics
      var stats = await _dbHelper.getDriverStatistics(driverId);
      if (stats == null) {
        await initializeDriverStatistics(driverId: driverId);
        stats = await _dbHelper.getDriverStatistics(driverId);
        if (stats == null) return false;
      }

      // Calculate new average rating
      final totalRatings = stats.completedTrips;
      final currentAverage = stats.averageRating;
      final newAverage = rating != null
        ? ((currentAverage * totalRatings) + rating) / (totalRatings + 1)
        : currentAverage;

      // Update statistics
      final updatedStats = stats.copyWith(
        completedTrips: stats.completedTrips + 1,
        totalPassengers: stats.totalPassengers + seatsBooked,
        averageRating: newAverage,
        totalEarnings: stats.totalEarnings + fareAmount,
        monthlyEarnings: stats.monthlyEarnings + fareAmount,
        weeklyEarnings: stats.weeklyEarnings + fareAmount,
        updatedAt: DateTime.now(),
      );

      await _dbHelper.updateDriverStatistics(updatedStats);
      return true;
    } catch (e) {
      print('Error updating driver stats on trip complete: $e');
      return false;
    }
  }

  /// Update driver statistics after trip cancellation
  /// Returns true if successful, false otherwise
  Future<bool> updateDriverStatsOnTripCancel({
    required String driverId,
  }) async {
    try {
      // Get or create statistics
      var stats = await _dbHelper.getDriverStatistics(driverId);
      if (stats == null) {
        await initializeDriverStatistics(driverId: driverId);
        stats = await _dbHelper.getDriverStatistics(driverId);
        if (stats == null) return false;
      }

      // Update statistics
      final updatedStats = stats.copyWith(
        cancelledTrips: stats.cancelledTrips + 1,
        updatedAt: DateTime.now(),
      );

      await _dbHelper.updateDriverStatistics(updatedStats);
      return true;
    } catch (e) {
      print('Error updating driver stats on trip cancel: $e');
      return false;
    }
  }

  /// Update passenger statistics after trip completion
  /// Returns true if successful, false otherwise
  Future<bool> updatePassengerStatsOnTripComplete({
    required String passengerId,
    required double? rating,
  }) async {
    try {
      // Get or create statistics
      var stats = await _dbHelper.getPassengerStatistics(passengerId);
      if (stats == null) {
        await initializePassengerStatistics(passengerId: passengerId);
        stats = await _dbHelper.getPassengerStatistics(passengerId);
        if (stats == null) return false;
      }

      // Calculate new average rating
      final totalRatings = stats.completedTrips;
      final currentAverage = stats.averageRating;
      final newAverage = rating != null
        ? ((currentAverage * totalRatings) + rating) / (totalRatings + 1)
        : currentAverage;

      // Calculate booking success rate
      final totalTrips = stats.completedTrips + stats.cancelledTrips + 1;
      final successRate = ((stats.completedTrips + 1) / totalTrips) * 100;

      // Update statistics
      final updatedStats = stats.copyWith(
        completedTrips: stats.completedTrips + 1,
        averageRating: newAverage,
        bookingSuccessRate: successRate,
        updatedAt: DateTime.now(),
      );

      await _dbHelper.updatePassengerStatistics(updatedStats);
      return true;
    } catch (e) {
      print('Error updating passenger stats on trip complete: $e');
      return false;
    }
  }

  /// Update passenger statistics after trip cancellation
  /// Returns true if successful, false otherwise
  Future<bool> updatePassengerStatsOnTripCancel({
    required String passengerId,
  }) async {
    try {
      // Get or create statistics
      var stats = await _dbHelper.getPassengerStatistics(passengerId);
      if (stats == null) {
        await initializePassengerStatistics(passengerId: passengerId);
        stats = await _dbHelper.getPassengerStatistics(passengerId);
        if (stats == null) return false;
      }

      // Calculate booking success rate
      final totalTrips = stats.completedTrips + stats.cancelledTrips + 1;
      final successRate = (stats.completedTrips / totalTrips) * 100;

      // Update statistics
      final updatedStats = stats.copyWith(
        cancelledTrips: stats.cancelledTrips + 1,
        bookingSuccessRate: successRate,
        updatedAt: DateTime.now(),
      );

      await _dbHelper.updatePassengerStatistics(updatedStats);
      return true;
    } catch (e) {
      print('Error updating passenger stats on trip cancel: $e');
      return false;
    }
  }

  /// Get driver statistics
  /// Returns driver statistics or null
  Future<DriverStatistics?> getDriverStats({
    required String driverId,
  }) async {
    try {
      return await _dbHelper.getDriverStatistics(driverId);
    } catch (e) {
      print('Error getting driver stats: $e');
      return null;
    }
  }

  /// Get passenger statistics
  /// Returns passenger statistics or null
  Future<PassengerStatistics?> getPassengerStats({
    required String passengerId,
  }) async {
    try {
      return await _dbHelper.getPassengerStatistics(passengerId);
    } catch (e) {
      print('Error getting passenger stats: $e');
      return null;
    }
  }

  /// Calculate driver earnings for a period
  /// Returns earnings amount
  Future<int> calculateEarnings({
    required String driverId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final history = await _dbHelper.getRideHistoryByDriver(driverId);
      final completedHistory = history.where((h) => h.isCompleted);

      if (startDate == null && endDate == null) {
        // Total earnings
        return completedHistory.fold<int>(
          0,
          (sum, h) => sum + (h.fareAmount ?? 0),
        );
      }

      // Filter by date range
      final filteredHistory = completedHistory.where((h) {
        final travelDate = DateTime.tryParse(h.travelDate);
        if (travelDate == null) return false;

        if (startDate != null && travelDate.isBefore(startDate)) return false;
        if (endDate != null && travelDate.isAfter(endDate)) return false;

        return true;
      });

      return filteredHistory.fold<int>(
        0,
        (sum, h) => sum + (h.fareAmount ?? 0),
      );
    } catch (e) {
      print('Error calculating earnings: $e');
      return 0;
    }
  }

  /// Calculate monthly earnings
  /// Returns earnings amount
  Future<int> calculateMonthlyEarnings({
    required String driverId,
    DateTime? month,
  }) async {
    try {
      final targetMonth = month ?? DateTime.now();
      final startDate = DateTime(targetMonth.year, targetMonth.month, 1);
      final endDate = DateTime(targetMonth.year, targetMonth.month + 1, 0);

      return await calculateEarnings(
        driverId: driverId,
        startDate: startDate,
        endDate: endDate,
      );
    } catch (e) {
      print('Error calculating monthly earnings: $e');
      return 0;
    }
  }

  /// Calculate weekly earnings
  /// Returns earnings amount
  Future<int> calculateWeeklyEarnings({
    required String driverId,
    DateTime? week,
  }) async {
    try {
      final targetDate = week ?? DateTime.now();
      final startDate = targetDate.subtract(Duration(days: targetDate.weekday - 1));
      final endDate = startDate.add(const Duration(days: 6));

      return await calculateEarnings(
        driverId: driverId,
        startDate: startDate,
        endDate: endDate,
      );
    } catch (e) {
      print('Error calculating weekly earnings: $e');
      return 0;
    }
  }

  /// Update driver acceptance rate
  /// Returns true if successful, false otherwise
  Future<bool> updateDriverAcceptanceRate({
    required String driverId,
    required int totalRequests,
    required int acceptedRequests,
  }) async {
    try {
      var stats = await _dbHelper.getDriverStatistics(driverId);
      if (stats == null) return false;

      final acceptanceRate = totalRequests > 0
        ? (acceptedRequests / totalRequests) * 100
        : 0.0;

      final updatedStats = stats.copyWith(
        acceptanceRate: acceptanceRate,
        updatedAt: DateTime.now(),
      );

      await _dbHelper.updateDriverStatistics(updatedStats);
      return true;
    } catch (e) {
      print('Error updating driver acceptance rate: $e');
      return false;
    }
  }

  /// Update driver response time
  /// Returns true if successful, false otherwise
  Future<bool> updateDriverResponseTime({
    required String driverId,
    required int responseTimeMinutes,
  }) async {
    try {
      var stats = await _dbHelper.getDriverStatistics(driverId);
      if (stats == null) return false;

      // Calculate average response time
      final totalResponses = stats.completedTrips + stats.cancelledTrips;
      final currentAverage = stats.responseTime;
      final newAverage = totalResponses > 0
        ? ((currentAverage * totalResponses) + responseTimeMinutes) ~/ (totalResponses + 1)
        : responseTimeMinutes;

      final updatedStats = stats.copyWith(
        responseTime: newAverage,
        updatedAt: DateTime.now(),
      );

      await _dbHelper.updateDriverStatistics(updatedStats);
      return true;
    } catch (e) {
      print('Error updating driver response time: $e');
      return false;
    }
  }

  /// Recalculate all statistics from history
  /// Returns true if successful, false otherwise
  Future<bool> recalculateStatistics({
    required String userId,
    required String userType,
  }) async {
    try {
      if (userType == 'driver') {
        return await _recalculateDriverStatistics(userId);
      } else if (userType == 'passenger') {
        return await _recalculatePassengerStatistics(userId);
      }
      return false;
    } catch (e) {
      print('Error recalculating statistics: $e');
      return false;
    }
  }

  /// Recalculate driver statistics from history
  Future<bool> _recalculateDriverStatistics(String driverId) async {
    try {
      final history = await _dbHelper.getRideHistoryByDriver(driverId);
      
      final completedTrips = history.where((h) => h.isCompleted).toList();
      final cancelledTrips = history.where((h) => h.isCancelled).toList();
      
      final totalPassengers = completedTrips.fold<int>(
        0,
        (sum, h) => sum + (h.seatsBooked ?? 0),
      );
      
      final totalEarnings = completedTrips.fold<int>(
        0,
        (sum, h) => sum + (h.fareAmount ?? 0),
      );
      
      final ratings = completedTrips
        .where((h) => h.driverRating != null)
        .map((h) => h.driverRating!)
        .toList();
      
      final averageRating = ratings.isNotEmpty
        ? ratings.reduce((a, b) => a + b) / ratings.length
        : 0.0;

      // Get or create statistics
      var stats = await _dbHelper.getDriverStatistics(driverId);
      if (stats == null) {
        await initializeDriverStatistics(driverId: driverId);
        stats = await _dbHelper.getDriverStatistics(driverId);
        if (stats == null) return false;
      }

      final updatedStats = stats.copyWith(
        completedTrips: completedTrips.length,
        cancelledTrips: cancelledTrips.length,
        totalPassengers: totalPassengers,
        averageRating: averageRating,
        totalEarnings: totalEarnings,
        updatedAt: DateTime.now(),
      );

      await _dbHelper.updateDriverStatistics(updatedStats);
      return true;
    } catch (e) {
      print('Error recalculating driver statistics: $e');
      return false;
    }
  }

  /// Recalculate passenger statistics from history
  Future<bool> _recalculatePassengerStatistics(String passengerId) async {
    try {
      final history = await _dbHelper.getRideHistoryByPassenger(passengerId);
      
      final completedTrips = history.where((h) => h.isCompleted).length;
      final cancelledTrips = history.where((h) => h.isCancelled).length;
      
      final ratings = history
        .where((h) => h.passengerRating != null)
        .map((h) => h.passengerRating!)
        .toList();
      
      final averageRating = ratings.isNotEmpty
        ? ratings.reduce((a, b) => a + b) / ratings.length
        : 0.0;

      final totalTrips = completedTrips + cancelledTrips;
      final bookingSuccessRate = totalTrips > 0
        ? (completedTrips / totalTrips) * 100
        : 0.0;

      // Get or create statistics
      var stats = await _dbHelper.getPassengerStatistics(passengerId);
      if (stats == null) {
        await initializePassengerStatistics(passengerId: passengerId);
        stats = await _dbHelper.getPassengerStatistics(passengerId);
        if (stats == null) return false;
      }

      final updatedStats = stats.copyWith(
        completedTrips: completedTrips,
        cancelledTrips: cancelledTrips,
        averageRating: averageRating,
        bookingSuccessRate: bookingSuccessRate,
        updatedAt: DateTime.now(),
      );

      await _dbHelper.updatePassengerStatistics(updatedStats);
      return true;
    } catch (e) {
      print('Error recalculating passenger statistics: $e');
      return false;
    }
  }
}
