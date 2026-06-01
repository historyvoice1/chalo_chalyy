import 'package:flutter/material.dart';
import 'package:chalo_chaly/models/trip_model.dart';
import 'package:chalo_chaly/services/trip_service.dart';

class TripProvider extends ChangeNotifier {
  final TripService _tripService = TripService();

  List<Trip> _userTrips = [];
  List<Trip> _upcomingTrips = [];
  List<Trip> _inProgressTrips = [];
  List<Trip> _completedTrips = [];
  List<Trip> _cancelledTrips = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Trip> get userTrips => _userTrips;
  List<Trip> get upcomingTrips => _upcomingTrips;
  List<Trip> get inProgressTrips => _inProgressTrips;
  List<Trip> get completedTrips => _completedTrips;
  List<Trip> get cancelledTrips => _cancelledTrips;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Create a trip
  Future<Map<String, dynamic>> createTrip({
    required String bookingId,
    required String driverId,
    required String passengerId,
    required String route,
    required String travelDate,
    required String travelTime,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _tripService.createTrip(
        bookingId: bookingId,
        driverId: driverId,
        passengerId: passengerId,
        route: route,
        travelDate: travelDate,
        travelTime: travelTime,
      );

      _isLoading = false;
      notifyListeners();

      return result;
    } catch (e) {
      _errorMessage = 'Failed to create trip: ${e.toString()}';
      _isLoading = false;
      notifyListeners();

      return {
        'success': false,
        'message': _errorMessage,
      };
    }
  }

  // Start a trip
  Future<Map<String, dynamic>> startTrip({
    required String tripId,
    required String driverName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _tripService.startTrip(
        tripId: tripId,
        driverName: driverName,
      );

      if (result['success']) {
        // Refresh trips
        final trip = result['trip'] as Trip;
        await loadUserTrips(trip.driverId, true);
      } else {
        _errorMessage = result['message'];
      }

      _isLoading = false;
      notifyListeners();

      return result;
    } catch (e) {
      _errorMessage = 'Failed to start trip: ${e.toString()}';
      _isLoading = false;
      notifyListeners();

      return {
        'success': false,
        'message': _errorMessage,
      };
    }
  }

  // Complete a trip
  Future<Map<String, dynamic>> completeTrip({
    required String tripId,
    required String driverName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _tripService.completeTrip(
        tripId: tripId,
        driverName: driverName,
      );

      if (result['success']) {
        // Refresh trips
        final trip = result['trip'] as Trip;
        await loadUserTrips(trip.driverId, true);
      } else {
        _errorMessage = result['message'];
      }

      _isLoading = false;
      notifyListeners();

      return result;
    } catch (e) {
      _errorMessage = 'Failed to complete trip: ${e.toString()}';
      _isLoading = false;
      notifyListeners();

      return {
        'success': false,
        'message': _errorMessage,
      };
    }
  }

  // Cancel a trip
  Future<Map<String, dynamic>> cancelTrip({
    required String tripId,
    required String cancelledBy,
    required String cancellationReason,
    required String cancellerName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _tripService.cancelTrip(
        tripId: tripId,
        cancelledBy: cancelledBy,
        cancellationReason: cancellationReason,
        cancellerName: cancellerName,
      );

      if (result['success']) {
        // Refresh trips
        final trip = result['trip'] as Trip;
        final isDriver = trip.driverId == cancelledBy;
        await loadUserTrips(cancelledBy, isDriver);
      } else {
        _errorMessage = result['message'];
      }

      _isLoading = false;
      notifyListeners();

      return result;
    } catch (e) {
      _errorMessage = 'Failed to cancel trip: ${e.toString()}';
      _isLoading = false;
      notifyListeners();

      return {
        'success': false,
        'message': _errorMessage,
      };
    }
  }

  // Load all user trips
  Future<void> loadUserTrips(String userId, bool isDriver) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _userTrips = await _tripService.getUserTrips(userId, isDriver);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load trips: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load upcoming trips
  Future<void> loadUpcomingTrips(String userId, bool isDriver) async {
    try {
      _upcomingTrips = await _tripService.getUpcomingTrips(userId, isDriver);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load upcoming trips: ${e.toString()}';
      notifyListeners();
    }
  }

  // Load in-progress trips
  Future<void> loadInProgressTrips(String userId, bool isDriver) async {
    try {
      _inProgressTrips = await _tripService.getInProgressTrips(userId, isDriver);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load in-progress trips: ${e.toString()}';
      notifyListeners();
    }
  }

  // Load completed trips
  Future<void> loadCompletedTrips(String userId, bool isDriver) async {
    try {
      _completedTrips = await _tripService.getCompletedTrips(userId, isDriver);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load completed trips: ${e.toString()}';
      notifyListeners();
    }
  }

  // Load cancelled trips
  Future<void> loadCancelledTrips(String userId, bool isDriver) async {
    try {
      _cancelledTrips = await _tripService.getCancelledTrips(userId, isDriver);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load cancelled trips: ${e.toString()}';
      notifyListeners();
    }
  }

  // Get trip by ID
  Future<Trip?> getTripById(String tripId) async {
    try {
      return await _tripService.getTripById(tripId);
    } catch (e) {
      return null;
    }
  }

  // Get trip by booking ID
  Future<Trip?> getTripByBooking(String bookingId) async {
    try {
      return await _tripService.getTripByBooking(bookingId);
    } catch (e) {
      return null;
    }
  }

  // Clear data
  void clearData() {
    _userTrips = [];
    _upcomingTrips = [];
    _inProgressTrips = [];
    _completedTrips = [];
    _cancelledTrips = [];
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }
}
