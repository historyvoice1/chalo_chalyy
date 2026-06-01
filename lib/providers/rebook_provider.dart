import 'package:flutter/foundation.dart';
import 'package:chalo_chaly/services/rebook_service.dart';
import 'package:chalo_chaly/models/ride_post_model.dart';
import 'package:chalo_chaly/models/passenger_request_model.dart';

class RebookProvider with ChangeNotifier {
  final RebookService _rebookService = RebookService();

  Map<String, dynamic>? _rideDataForRebook;
  Map<String, dynamic>? _ridePostDataForRepost;
  List<RidePost> _similarRides = [];
  List<Map<String, dynamic>> _frequentRoutes = [];
  List<Map<String, dynamic>> _rebookSuggestions = [];
  bool _isLoading = false;
  String? _errorMessage;

  Map<String, dynamic>? get rideDataForRebook => _rideDataForRebook;
  Map<String, dynamic>? get ridePostDataForRepost => _ridePostDataForRepost;
  List<RidePost> get similarRides => _similarRides;
  List<Map<String, dynamic>> get frequentRoutes => _frequentRoutes;
  List<Map<String, dynamic>> get rebookSuggestions => _rebookSuggestions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Get ride data for rebooking (passenger perspective)
  Future<void> loadRideDataForRebook(String historyId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _rideDataForRebook = await _rebookService.getRideDataForRebook(
        historyId: historyId,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading ride data: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get ride post data for reposting (driver perspective)
  Future<void> loadRidePostDataForRepost(String historyId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _ridePostDataForRepost = await _rebookService.getRidePostDataForRepost(
        historyId: historyId,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading ride post data: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Search for similar rides
  Future<void> searchSimilarRides(String historyId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _similarRides = await _rebookService.searchSimilarRides(
        historyId: historyId,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error searching similar rides: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Search rides with the same driver
  Future<List<RidePost>> searchRidesWithSameDriver(String historyId) async {
    try {
      return await _rebookService.searchRidesWithSameDriver(
        historyId: historyId,
      );
    } catch (e) {
      _errorMessage = 'Error searching rides with same driver: ${e.toString()}';
      notifyListeners();
      return [];
    }
  }

  /// Get frequently traveled routes
  Future<void> loadFrequentRoutes({
    required String userId,
    required String userType,
    int limit = 5,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _frequentRoutes = await _rebookService.getFrequentRoutes(
        userId: userId,
        userType: userType,
        limit: limit,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading frequent routes: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get suggested fare
  Future<int?> getSuggestedFare({
    required String fromCity,
    required String toCity,
    required String userId,
  }) async {
    try {
      return await _rebookService.getSuggestedFare(
        fromCity: fromCity,
        toCity: toCity,
        userId: userId,
      );
    } catch (e) {
      _errorMessage = 'Error getting suggested fare: ${e.toString()}';
      notifyListeners();
      return null;
    }
  }

  /// Get last ride for a route
  Future<dynamic> getLastRideForRoute({
    required String fromCity,
    required String toCity,
    required String userId,
    required String userType,
  }) async {
    try {
      return await _rebookService.getLastRideForRoute(
        fromCity: fromCity,
        toCity: toCity,
        userId: userId,
        userType: userType,
      );
    } catch (e) {
      _errorMessage = 'Error getting last ride: ${e.toString()}';
      notifyListeners();
      return null;
    }
  }

  /// Check if user has traveled this route before
  Future<bool> hasUserTraveledRoute({
    required String fromCity,
    required String toCity,
    required String userId,
    required String userType,
  }) async {
    try {
      return await _rebookService.hasUserTraveledRoute(
        fromCity: fromCity,
        toCity: toCity,
        userId: userId,
        userType: userType,
      );
    } catch (e) {
      return false;
    }
  }

  /// Get rebook suggestions
  Future<void> loadRebookSuggestions({
    required String userId,
    required String userType,
    int limit = 3,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _rebookSuggestions = await _rebookService.getRebookSuggestions(
        userId: userId,
        userType: userType,
        limit: limit,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading rebook suggestions: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Auto-fill passenger request from history
  Future<PassengerRequest?> autoFillPassengerRequest({
    required String historyId,
    required String passengerId,
  }) async {
    try {
      return await _rebookService.autoFillPassengerRequest(
        historyId: historyId,
        passengerId: passengerId,
      );
    } catch (e) {
      _errorMessage = 'Error auto-filling passenger request: ${e.toString()}';
      notifyListeners();
      return null;
    }
  }

  /// Auto-fill ride post from history
  Future<RidePost?> autoFillRidePost({
    required String historyId,
    required String driverId,
  }) async {
    try {
      return await _rebookService.autoFillRidePost(
        historyId: historyId,
        driverId: driverId,
      );
    } catch (e) {
      _errorMessage = 'Error auto-filling ride post: ${e.toString()}';
      notifyListeners();
      return null;
    }
  }

  /// Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Clear data
  void clearData() {
    _rideDataForRebook = null;
    _ridePostDataForRepost = null;
    _similarRides = [];
    _frequentRoutes = [];
    _rebookSuggestions = [];
    notifyListeners();
  }
}
