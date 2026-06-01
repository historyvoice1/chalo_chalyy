import 'package:chalo_chaly/database/database_helper.dart';
import 'package:chalo_chaly/models/ride_history_model.dart';
import 'package:chalo_chaly/models/booking_model.dart';
import 'package:chalo_chaly/models/trip_model.dart';
import 'package:chalo_chaly/models/rating_model.dart';
import 'package:uuid/uuid.dart';

class RideHistoryService {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final Uuid _uuid = const Uuid();

  /// Create ride history from completed trip
  /// Returns the history ID if successful, null otherwise
  Future<String?> createHistoryFromTrip({
    required String tripId,
  }) async {
    try {
      // Get trip details
      final trip = await _dbHelper.getTripById(tripId);
      if (trip == null) {
        throw Exception('Trip not found');
      }

      // Get booking details
      final booking = await _dbHelper.getBookingById(trip.bookingId);
      if (booking == null) {
        throw Exception('Booking not found');
      }

      // Get ratings if available
      final driverRating = await _dbHelper.getRatingByBookingAndReviewer(
        bookingId: booking.id ?? '',
        reviewerId: booking.passengerId,
      );
      
      final passengerRating = await _dbHelper.getRatingByBookingAndReviewer(
        bookingId: booking.id ?? '',
        reviewerId: booking.driverId,
      );

      // Get ride post details if available
      final ridePost = booking.ridePostId != null 
        ? await _dbHelper.getRidePostById(booking.ridePostId!)
        : null;

      // Create history
      final history = RideHistory(
        id: _uuid.v4(),
        rideId: booking.ridePostId,
        driverId: booking.driverId,
        passengerId: booking.passengerId,
        route: booking.route ?? '',
        travelDate: booking.travelDate ?? '',
        travelTime: booking.travelTime ?? '',
        status: trip.status,
        createdAt: booking.createdAt,
        completedAt: trip.completedAt,
        driverName: booking.driverName,
        passengerName: booking.passengerName,
        vehicleName: ridePost?.vehicleName,
        vehicleNumber: ridePost?.vehicleNumber,
        fareAmount: ridePost?.farePerSeat != null 
          ? ridePost!.farePerSeat * booking.requestedSeats
          : null,
        seatsBooked: booking.requestedSeats,
        driverRating: driverRating?.rating.toDouble(),
        passengerRating: passengerRating?.rating.toDouble(),
        cancellationReason: trip.cancellationReason,
        cancelledBy: trip.cancelledBy,
      );

      await _dbHelper.insertRideHistory(history);
      return history.id;
    } catch (e) {
      print('Error creating history from trip: $e');
      return null;
    }
  }

  /// Create ride history manually
  /// Returns the history ID if successful, null otherwise
  Future<String?> createHistory({
    required RideHistory history,
  }) async {
    try {
      final historyWithId = history.copyWith(
        id: history.id ?? _uuid.v4(),
        createdAt: history.createdAt ?? DateTime.now(),
      );
      
      await _dbHelper.insertRideHistory(historyWithId);
      return historyWithId.id;
    } catch (e) {
      print('Error creating history: $e');
      return null;
    }
  }

  /// Get all ride history for a user
  /// Returns list of ride history
  Future<List<RideHistory>> getHistory({
    required String userId,
    String? userType,
  }) async {
    try {
      if (userType == 'driver') {
        return await _dbHelper.getRideHistoryByDriver(userId);
      } else if (userType == 'passenger') {
        return await _dbHelper.getRideHistoryByPassenger(userId);
      } else {
        // Get both driver and passenger history
        final driverHistory = await _dbHelper.getRideHistoryByDriver(userId);
        final passengerHistory = await _dbHelper.getRideHistoryByPassenger(userId);
        
        final combined = [...driverHistory, ...passengerHistory];
        combined.sort((a, b) => 
          (b.completedAt ?? b.createdAt ?? DateTime.now())
            .compareTo(a.completedAt ?? a.createdAt ?? DateTime.now())
        );
        
        return combined;
      }
    } catch (e) {
      print('Error getting history: $e');
      return [];
    }
  }

  /// Get driver ride history
  /// Returns list of ride history
  Future<List<RideHistory>> getDriverHistory({
    required String driverId,
  }) async {
    try {
      return await _dbHelper.getRideHistoryByDriver(driverId);
    } catch (e) {
      print('Error getting driver history: $e');
      return [];
    }
  }

  /// Get passenger ride history
  /// Returns list of ride history
  Future<List<RideHistory>> getPassengerHistory({
    required String passengerId,
  }) async {
    try {
      return await _dbHelper.getRideHistoryByPassenger(passengerId);
    } catch (e) {
      print('Error getting passenger history: $e');
      return [];
    }
  }

  /// Get ride history by status
  /// Returns filtered list of ride history
  Future<List<RideHistory>> getHistoryByStatus({
    required String userId,
    required String status,
    String? userType,
  }) async {
    try {
      final allHistory = await getHistory(userId: userId, userType: userType);
      return allHistory.where((h) => h.status == status).toList();
    } catch (e) {
      print('Error getting history by status: $e');
      return [];
    }
  }

  /// Get completed trips
  /// Returns list of completed ride history
  Future<List<RideHistory>> getCompletedTrips({
    required String userId,
    String? userType,
  }) async {
    return await getHistoryByStatus(
      userId: userId,
      status: 'completed',
      userType: userType,
    );
  }

  /// Get cancelled trips
  /// Returns list of cancelled ride history
  Future<List<RideHistory>> getCancelledTrips({
    required String userId,
    String? userType,
  }) async {
    return await getHistoryByStatus(
      userId: userId,
      status: 'cancelled',
      userType: userType,
    );
  }

  /// Search ride history by route
  /// Returns filtered list of ride history
  Future<List<RideHistory>> searchHistory({
    required String userId,
    required String query,
    String? userType,
  }) async {
    try {
      final allHistory = await getHistory(userId: userId, userType: userType);
      
      if (query.isEmpty) return allHistory;

      return allHistory.where((h) {
        final route = h.route.toLowerCase();
        final searchQuery = query.toLowerCase();
        return route.contains(searchQuery);
      }).toList();
    } catch (e) {
      print('Error searching history: $e');
      return [];
    }
  }

  /// Get ride history by date range
  /// Returns filtered list of ride history
  Future<List<RideHistory>> getHistoryByDateRange({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
    String? userType,
  }) async {
    try {
      final allHistory = await getHistory(userId: userId, userType: userType);
      
      return allHistory.where((h) {
        final travelDate = DateTime.tryParse(h.travelDate);
        if (travelDate == null) return false;
        
        return travelDate.isAfter(startDate.subtract(const Duration(days: 1))) &&
               travelDate.isBefore(endDate.add(const Duration(days: 1)));
      }).toList();
    } catch (e) {
      print('Error getting history by date range: $e');
      return [];
    }
  }

  /// Get ride history count
  /// Returns count of rides
  Future<Map<String, int>> getHistoryCount({
    required String userId,
    String? userType,
  }) async {
    try {
      final allHistory = await getHistory(userId: userId, userType: userType);
      
      final completed = allHistory.where((h) => h.isCompleted).length;
      final cancelled = allHistory.where((h) => h.isCancelled).length;
      
      return {
        'total': allHistory.length,
        'completed': completed,
        'cancelled': cancelled,
      };
    } catch (e) {
      print('Error getting history count: $e');
      return {'total': 0, 'completed': 0, 'cancelled': 0};
    }
  }

  /// Get unique routes from history
  /// Returns list of unique routes
  Future<List<String>> getUniqueRoutes({
    required String userId,
    String? userType,
  }) async {
    try {
      final allHistory = await getHistory(userId: userId, userType: userType);
      final routes = allHistory.map((h) => h.route).toSet().toList();
      routes.sort();
      return routes;
    } catch (e) {
      print('Error getting unique routes: $e');
      return [];
    }
  }

  /// Get ride history details by ID
  /// Returns ride history or null
  Future<RideHistory?> getHistoryById({
    required String historyId,
  }) async {
    try {
      return await _dbHelper.getRideHistoryById(historyId);
    } catch (e) {
      print('Error getting history by ID: $e');
      return null;
    }
  }

  /// Get total passengers served (for drivers)
  /// Returns count of unique passengers
  Future<int> getTotalPassengersServed({
    required String driverId,
  }) async {
    try {
      final history = await getDriverHistory(driverId: driverId);
      final completedHistory = history.where((h) => h.isCompleted);
      final uniquePassengers = completedHistory.map((h) => h.passengerId).toSet();
      return uniquePassengers.length;
    } catch (e) {
      print('Error getting total passengers served: $e');
      return 0;
    }
  }

  /// Get previous drivers (for passengers)
  /// Returns list of unique driver IDs
  Future<List<String>> getPreviousDrivers({
    required String passengerId,
  }) async {
    try {
      final history = await getPassengerHistory(passengerId: passengerId);
      final completedHistory = history.where((h) => h.isCompleted);
      final uniqueDrivers = completedHistory.map((h) => h.driverId).toSet().toList();
      return uniqueDrivers;
    } catch (e) {
      print('Error getting previous drivers: $e');
      return [];
    }
  }

  /// Get ride history with a specific user
  /// Returns list of ride history
  Future<List<RideHistory>> getHistoryWithUser({
    required String userId,
    required String otherUserId,
  }) async {
    try {
      final allHistory = await getHistory(userId: userId);
      
      return allHistory.where((h) {
        return (h.driverId == otherUserId || h.passengerId == otherUserId);
      }).toList();
    } catch (e) {
      print('Error getting history with user: $e');
      return [];
    }
  }
}
