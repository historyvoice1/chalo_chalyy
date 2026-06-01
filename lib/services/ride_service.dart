import 'package:chalo_chaly/database/database_helper.dart';
import 'package:chalo_chaly/models/ride_post_model.dart';
import 'package:chalo_chaly/models/passenger_request_model.dart';
import 'package:chalo_chaly/models/city_model.dart';
import 'package:chalo_chaly/services/activity_log_service.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

class RideService {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final ActivityLogService _activityLogService = ActivityLogService();
  static const uuid = Uuid();

  // Post a new ride
  Future<Map<String, dynamic>> postRide({
    required String driverId,
    required String fromCity,
    required String toCity,
    required DateTime travelDate,
    required String travelDay,
    required String travelTime,
    required String mobileNumber,
    required String vehicleName,
    required String vehicleModel,
    required String vehicleNumber,
    required bool acAvailable,
    required int availableSeats,
    required int farePerSeat,
  }) async {
    try {
      // Validate date is within 3 days
      if (!_isValidTravelDate(travelDate)) {
        return {
          'success': false,
          'message': 'Travel date must be within the next 3 days',
        };
      }

      final now = DateTime.now();
      final expiresAt = travelDate.add(const Duration(hours: 72));

      final ridePost = RidePost(
        id: uuid.v4(),
        driverId: driverId,
        fromCity: fromCity,
        toCity: toCity,
        travelDate: travelDate,
        travelDay: travelDay,
        travelTime: travelTime,
        mobileNumber: mobileNumber,
        vehicleName: vehicleName,
        vehicleModel: vehicleModel,
        vehicleNumber: vehicleNumber,
        acAvailable: acAvailable,
        availableSeats: availableSeats,
        farePerSeat: farePerSeat,
        status: 'active',
        createdAt: now,
        expiresAt: expiresAt,
      );

      await _databaseHelper.insertRidePost(ridePost);

      // Log activity
      await _activityLogService.logRidePosted(
        driverId: driverId,
        rideId: ridePost.id ?? '',
        route: '$fromCity → $toCity',
      );

      return {
        'success': true,
        'message': 'Ride posted successfully',
        'ridePost': ridePost,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to post ride: ${e.toString()}',
      };
    }
  }

  // Get rides by driver
  Future<List<RidePost>> getDriverRides(String driverId) async {
    try {
      return await _databaseHelper.getRidePostsByDriver(driverId);
    } catch (e) {
      return [];
    }
  }

  // Search rides by route
  Future<List<RidePost>> searchRidesByRoute(String fromCity, String toCity) async {
    try {
      final rides = await _databaseHelper.searchRidesByRoute(fromCity, toCity);
      // Filter out expired rides
      return rides.where((ride) => ride.isActive).toList();
    } catch (e) {
      return [];
    }
  }

  // Update ride
  Future<bool> updateRide(RidePost ridePost) async {
    try {
      final result = await _databaseHelper.updateRidePost(ridePost);
      return result > 0;
    } catch (e) {
      return false;
    }
  }

  // Delete ride
  Future<bool> deleteRide(String rideId) async {
    try {
      final result = await _databaseHelper.deleteRidePost(rideId);
      return result > 0;
    } catch (e) {
      return false;
    }
  }

  // Expire old rides
  Future<int> expireOldRides() async {
    try {
      return await _databaseHelper.expireRidePosts();
    } catch (e) {
      return 0;
    }
  }

  // Post a passenger request
  Future<Map<String, dynamic>> postPassengerRequest({
    required String passengerId,
    required String fromCity,
    required String toCity,
    required DateTime travelDate,
    required String travelDay,
    required String travelTime,
    required String mobileNumber,
    required int passengerCount,
  }) async {
    try {
      // Validate date is within 3 days
      if (!_isValidTravelDate(travelDate)) {
        return {
          'success': false,
          'message': 'Travel date must be within the next 3 days',
        };
      }

      final now = DateTime.now();
      final expiresAt = travelDate.add(const Duration(hours: 72));

      final request = PassengerRequest(
        id: uuid.v4(),
        passengerId: passengerId,
        fromCity: fromCity,
        toCity: toCity,
        travelDate: travelDate,
        travelDay: travelDay,
        travelTime: travelTime,
        mobileNumber: mobileNumber,
        passengerCount: passengerCount,
        status: 'active',
        createdAt: now,
        expiresAt: expiresAt,
      );

      await _databaseHelper.insertPassengerRequest(request);

      return {
        'success': true,
        'message': 'Travel request posted successfully',
        'request': request,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to post travel request: ${e.toString()}',
      };
    }
  }

  // Get passenger requests
  Future<List<PassengerRequest>> getPassengerRequests(String passengerId) async {
    try {
      return await _databaseHelper.getPassengerRequestsByPassenger(passengerId);
    } catch (e) {
      return [];
    }
  }

  // Search passenger requests by route
  Future<List<PassengerRequest>> searchPassengerRequestsByRoute(
    String fromCity,
    String toCity,
  ) async {
    try {
      final requests = await _databaseHelper.searchPassengerRequestsByRoute(fromCity, toCity);
      // Filter out expired requests
      return requests.where((req) => req.isActive).toList();
    } catch (e) {
      return [];
    }
  }

  // Update passenger request
  Future<bool> updatePassengerRequest(PassengerRequest request) async {
    try {
      final result = await _databaseHelper.updatePassengerRequest(request);
      return result > 0;
    } catch (e) {
      return false;
    }
  }

  // Delete passenger request
  Future<bool> deletePassengerRequest(String requestId) async {
    try {
      final result = await _databaseHelper.deletePassengerRequest(requestId);
      return result > 0;
    } catch (e) {
      return false;
    }
  }

  // Expire old passenger requests
  Future<int> expireOldPassengerRequests() async {
    try {
      return await _databaseHelper.expirePassengerRequests();
    } catch (e) {
      return 0;
    }
  }

  // Get all cities
  Future<List<City>> getAllCities() async {
    try {
      return await _databaseHelper.getAllCities();
    } catch (e) {
      return [];
    }
  }

  // Search cities
  Future<List<City>> searchCities(String query) async {
    try {
      if (query.isEmpty) {
        return await getAllCities();
      }
      return await _databaseHelper.searchCities(query);
    } catch (e) {
      return [];
    }
  }

  // Validate travel date is within 3 days
  bool _isValidTravelDate(DateTime travelDate) {
    final now = DateTime.now();
    final maxDate = now.add(const Duration(days: 3));
    
    // Normalize dates to compare only date part
    final normalizedNow = DateTime(now.year, now.month, now.day);
    final normalizedTravelDate = DateTime(travelDate.year, travelDate.month, travelDate.day);
    final normalizedMaxDate = DateTime(maxDate.year, maxDate.month, maxDate.day);

    return normalizedTravelDate.isAfter(normalizedNow.subtract(const Duration(days: 1))) &&
        normalizedTravelDate.isBefore(normalizedMaxDate.add(const Duration(days: 1)));
  }

  // Get available dates (next 3 days)
  List<DateTime> getAvailableDates() {
    final now = DateTime.now();
    final dates = <DateTime>[];
    
    for (int i = 0; i <= 3; i++) {
      dates.add(DateTime(now.year, now.month, now.day + i));
    }
    
    return dates;
  }

  // Get day name from date
  String getDayName(DateTime date) {
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[date.weekday - 1];
  }

  // Format date for display
  String formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }
}
