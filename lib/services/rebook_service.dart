import 'package:chalo_chaly/database/database_helper.dart';
import 'package:chalo_chaly/models/ride_history_model.dart';
import 'package:chalo_chaly/models/ride_post_model.dart';
import 'package:chalo_chaly/models/passenger_request_model.dart';

class RebookService {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  /// Get ride data for rebooking (passenger perspective)
  /// Returns map with pre-filled data
  Future<Map<String, dynamic>?> getRideDataForRebook({
    required String historyId,
  }) async {
    try {
      final history = await _dbHelper.getRideHistoryById(historyId);
      if (history == null) {
        throw Exception('Ride history not found');
      }

      // Parse route
      final routeParts = history.route.split('→').map((s) => s.trim()).toList();
      final fromCity = routeParts.isNotEmpty ? routeParts[0] : '';
      final toCity = routeParts.length > 1 ? routeParts[1] : '';

      return {
        'from_city': fromCity,
        'to_city': toCity,
        'travel_date': history.travelDate,
        'travel_time': history.travelTime,
        'seats_needed': history.seatsBooked ?? 1,
        'previous_fare': history.fareAmount,
        'previous_driver_id': history.driverId,
        'previous_driver_name': history.driverName,
        'vehicle_name': history.vehicleName,
        'vehicle_number': history.vehicleNumber,
      };
    } catch (e) {
      print('Error getting ride data for rebook: $e');
      return null;
    }
  }

  /// Get ride post data for reposting (driver perspective)
  /// Returns map with pre-filled data
  Future<Map<String, dynamic>?> getRidePostDataForRepost({
    required String historyId,
  }) async {
    try {
      final history = await _dbHelper.getRideHistoryById(historyId);
      if (history == null) {
        throw Exception('Ride history not found');
      }

      // Parse route
      final routeParts = history.route.split('→').map((s) => s.trim()).toList();
      final fromCity = routeParts.isNotEmpty ? routeParts[0] : '';
      final toCity = routeParts.length > 1 ? routeParts[1] : '';

      // Calculate fare per seat
      final farePerSeat = history.fareAmount != null && history.seatsBooked != null && history.seatsBooked! > 0
        ? (history.fareAmount! / history.seatsBooked!).round()
        : null;

      return {
        'from_city': fromCity,
        'to_city': toCity,
        'travel_date': history.travelDate,
        'travel_time': history.travelTime,
        'vehicle_name': history.vehicleName,
        'vehicle_number': history.vehicleNumber,
        'fare_per_seat': farePerSeat,
        'previous_passenger_id': history.passengerId,
        'previous_passenger_name': history.passengerName,
      };
    } catch (e) {
      print('Error getting ride post data for repost: $e');
      return null;
    }
  }

  /// Search for similar rides based on history
  /// Returns list of matching ride posts
  Future<List<RidePost>> searchSimilarRides({
    required String historyId,
  }) async {
    try {
      final history = await _dbHelper.getRideHistoryById(historyId);
      if (history == null) {
        throw Exception('Ride history not found');
      }

      // Parse route
      final routeParts = history.route.split('→').map((s) => s.trim()).toList();
      final fromCity = routeParts.isNotEmpty ? routeParts[0] : '';
      final toCity = routeParts.length > 1 ? routeParts[1] : '';

      if (fromCity.isEmpty || toCity.isEmpty) {
        return [];
      }

      // Search for rides with same route
      final rides = await _dbHelper.searchRidesByRoute(fromCity, toCity);
      
      // Filter active rides only
      return rides.where((ride) => ride.status == 'active').toList();
    } catch (e) {
      print('Error searching similar rides: $e');
      return [];
    }
  }

  /// Search for rides with the same driver from history
  /// Returns list of matching ride posts
  Future<List<RidePost>> searchRidesWithSameDriver({
    required String historyId,
  }) async {
    try {
      final history = await _dbHelper.getRideHistoryById(historyId);
      if (history == null) {
        throw Exception('Ride history not found');
      }

      // Get all active rides by this driver
      final rides = await _dbHelper.getRidePostsByDriver(history.driverId);
      
      // Filter active rides only
      return rides.where((ride) => ride.status == 'active').toList();
    } catch (e) {
      print('Error searching rides with same driver: $e');
      return [];
    }
  }

  /// Get frequently traveled routes for a user
  /// Returns list of routes with frequency count
  Future<List<Map<String, dynamic>>> getFrequentRoutes({
    required String userId,
    required String userType,
    int limit = 5,
  }) async {
    try {
      List<RideHistory> history;
      
      if (userType == 'driver') {
        history = await _dbHelper.getRideHistoryByDriver(userId);
      } else {
        history = await _dbHelper.getRideHistoryByPassenger(userId);
      }

      // Count route frequencies
      final routeCount = <String, int>{};
      final routeData = <String, Map<String, dynamic>>{};
      
      for (var ride in history) {
        if (ride.isCompleted) {
          routeCount[ride.route] = (routeCount[ride.route] ?? 0) + 1;
          
          if (!routeData.containsKey(ride.route)) {
            final routeParts = ride.route.split('→').map((s) => s.trim()).toList();
            routeData[ride.route] = {
              'route': ride.route,
              'from_city': routeParts.isNotEmpty ? routeParts[0] : '',
              'to_city': routeParts.length > 1 ? routeParts[1] : '',
              'last_travel_date': ride.travelDate,
              'last_travel_time': ride.travelTime,
              'count': 0,
            };
          }
        }
      }

      // Sort by frequency
      final sortedRoutes = routeCount.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      // Build result
      final result = <Map<String, dynamic>>[];
      for (var entry in sortedRoutes.take(limit)) {
        final data = routeData[entry.key]!;
        data['count'] = entry.value;
        result.add(data);
      }

      return result;
    } catch (e) {
      print('Error getting frequent routes: $e');
      return [];
    }
  }

  /// Get suggested fare based on history
  /// Returns suggested fare amount
  Future<int?> getSuggestedFare({
    required String fromCity,
    required String toCity,
    required String userId,
  }) async {
    try {
      final history = await _dbHelper.getRideHistoryByDriver(userId);
      final route = '$fromCity → $toCity';
      
      // Get completed rides for this route
      final matchingRides = history.where((h) => 
        h.route == route && h.isCompleted && h.fareAmount != null && h.seatsBooked != null
      ).toList();

      if (matchingRides.isEmpty) return null;

      // Calculate average fare per seat
      final totalFarePerSeat = matchingRides.fold<double>(
        0.0,
        (sum, h) => sum + (h.fareAmount! / h.seatsBooked!),
      );

      final averageFarePerSeat = (totalFarePerSeat / matchingRides.length).round();
      return averageFarePerSeat;
    } catch (e) {
      print('Error getting suggested fare: $e');
      return null;
    }
  }

  /// Get last ride details for a route
  /// Returns ride history or null
  Future<RideHistory?> getLastRideForRoute({
    required String fromCity,
    required String toCity,
    required String userId,
    required String userType,
  }) async {
    try {
      List<RideHistory> history;
      
      if (userType == 'driver') {
        history = await _dbHelper.getRideHistoryByDriver(userId);
      } else {
        history = await _dbHelper.getRideHistoryByPassenger(userId);
      }

      final route = '$fromCity → $toCity';
      
      // Get last completed ride for this route
      final matchingRides = history.where((h) => 
        h.route == route && h.isCompleted
      ).toList();

      if (matchingRides.isEmpty) return null;

      // Sort by date (most recent first)
      matchingRides.sort((a, b) {
        final dateA = a.completedAt ?? a.createdAt ?? DateTime.now();
        final dateB = b.completedAt ?? b.createdAt ?? DateTime.now();
        return dateB.compareTo(dateA);
      });

      return matchingRides.first;
    } catch (e) {
      print('Error getting last ride for route: $e');
      return null;
    }
  }

  /// Check if user has traveled this route before
  /// Returns true if route exists in history
  Future<bool> hasUserTraveledRoute({
    required String fromCity,
    required String toCity,
    required String userId,
    required String userType,
  }) async {
    try {
      final lastRide = await getLastRideForRoute(
        fromCity: fromCity,
        toCity: toCity,
        userId: userId,
        userType: userType,
      );
      
      return lastRide != null;
    } catch (e) {
      print('Error checking if user traveled route: $e');
      return false;
    }
  }

  /// Get rebook suggestions for a user
  /// Returns list of suggested routes with data
  Future<List<Map<String, dynamic>>> getRebookSuggestions({
    required String userId,
    required String userType,
    int limit = 3,
  }) async {
    try {
      // Get frequent routes
      final frequentRoutes = await getFrequentRoutes(
        userId: userId,
        userType: userType,
        limit: limit,
      );

      // Enhance with additional data
      for (var route in frequentRoutes) {
        final fromCity = route['from_city'] as String;
        final toCity = route['to_city'] as String;

        if (userType == 'passenger') {
          // Search for available rides
          final availableRides = await _dbHelper.searchRidesByRoute(fromCity, toCity);
          route['available_rides'] = availableRides.where((r) => r.status == 'active').length;
        } else {
          // Get suggested fare
          final suggestedFare = await getSuggestedFare(
            fromCity: fromCity,
            toCity: toCity,
            userId: userId,
          );
          route['suggested_fare'] = suggestedFare;
        }
      }

      return frequentRoutes;
    } catch (e) {
      print('Error getting rebook suggestions: $e');
      return [];
    }
  }

  /// Auto-fill passenger request from history
  /// Returns passenger request with pre-filled data
  Future<PassengerRequest?> autoFillPassengerRequest({
    required String historyId,
    required String passengerId,
  }) async {
    try {
      final data = await getRideDataForRebook(historyId: historyId);
      if (data == null) return null;

      // Get passenger details
      final passenger = await _dbHelper.getUserById(passengerId);
      if (passenger == null) return null;

      // Create passenger request with auto-filled data
      final request = PassengerRequest(
        passengerId: passengerId,
        fromCity: data['from_city'] as String,
        toCity: data['to_city'] as String,
        travelDate: DateTime.parse(data['travel_date'] as String),
        travelDay: '', // Will be calculated
        travelTime: data['travel_time'] as String,
        mobileNumber: passenger.mobileNumber,
        passengerCount: data['seats_needed'] as int,
        // passengerName is not a field in PassengerRequest model
      );

      return request;
    } catch (e) {
      print('Error auto-filling passenger request: $e');
      return null;
    }
  }

  /// Auto-fill ride post from history
  /// Returns ride post with pre-filled data
  Future<RidePost?> autoFillRidePost({
    required String historyId,
    required String driverId,
  }) async {
    try {
      final data = await getRidePostDataForRepost(historyId: historyId);
      if (data == null) return null;

      // Get driver details
      final driver = await _dbHelper.getUserById(driverId);
      if (driver == null) return null;

      // Create ride post with auto-filled data
      final ridePost = RidePost(
        driverId: driverId,
        fromCity: data['from_city'] as String,
        toCity: data['to_city'] as String,
        travelDate: DateTime.parse(data['travel_date'] as String),
        travelDay: '', // Will be calculated
        travelTime: data['travel_time'] as String,
        mobileNumber: driver.mobileNumber,
        vehicleName: data['vehicle_name'] as String? ?? '',
        vehicleModel: '', // Not stored in history
        vehicleNumber: data['vehicle_number'] as String? ?? '',
        acAvailable: false, // Not stored in history
        availableSeats: 1, // Default
        farePerSeat: data['fare_per_seat'] as int? ?? 0,
        // driverName is not a field in RidePost model
      );

      return ridePost;
    } catch (e) {
      print('Error auto-filling ride post: $e');
      return null;
    }
  }
}
