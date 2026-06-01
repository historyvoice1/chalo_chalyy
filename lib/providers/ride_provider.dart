import 'package:flutter/material.dart';
import 'package:chalo_chaly/models/ride_post_model.dart';
import 'package:chalo_chaly/models/passenger_request_model.dart';
import 'package:chalo_chaly/models/city_model.dart';
import 'package:chalo_chaly/services/ride_service.dart';

class RideProvider extends ChangeNotifier {
  final RideService _rideService = RideService();

  List<RidePost> _rideSearchResults = [];
  List<PassengerRequest> _passengerSearchResults = [];
  List<City> _cities = [];
  List<City> _filteredCities = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<RidePost> get rideSearchResults => _rideSearchResults;
  List<PassengerRequest> get passengerSearchResults => _passengerSearchResults;
  List<City> get cities => _cities;
  List<City> get filteredCities => _filteredCities;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Initialize cities
  Future<void> initializeCities() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _cities = await _rideService.getAllCities();
      _filteredCities = _cities;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load cities: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Search cities
  void searchCities(String query) {
    if (query.isEmpty) {
      _filteredCities = _cities;
    } else {
      _filteredCities = _cities
          .where((city) =>
              city.cityName.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }

  // Post a ride
  Future<bool> postRide({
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
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _rideService.postRide(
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
      );

      if (result['success']) {
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Failed to post ride: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Search rides by route
  Future<void> searchRidesByRoute(String fromCity, String toCity) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _rideSearchResults = await _rideService.searchRidesByRoute(fromCity, toCity);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to search rides: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Post passenger request
  Future<bool> postPassengerRequest({
    required String passengerId,
    required String fromCity,
    required String toCity,
    required DateTime travelDate,
    required String travelDay,
    required String travelTime,
    required String mobileNumber,
    required int passengerCount,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _rideService.postPassengerRequest(
        passengerId: passengerId,
        fromCity: fromCity,
        toCity: toCity,
        travelDate: travelDate,
        travelDay: travelDay,
        travelTime: travelTime,
        mobileNumber: mobileNumber,
        passengerCount: passengerCount,
      );

      if (result['success']) {
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Failed to post request: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Search passenger requests by route
  Future<void> searchPassengerRequestsByRoute(String fromCity, String toCity) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _passengerSearchResults =
          await _rideService.searchPassengerRequestsByRoute(fromCity, toCity);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to search requests: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get available dates
  List<DateTime> getAvailableDates() {
    return _rideService.getAvailableDates();
  }

  // Get day name
  String getDayName(DateTime date) {
    return _rideService.getDayName(date);
  }

  // Format date
  String formatDate(DateTime date) {
    return _rideService.formatDate(date);
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
