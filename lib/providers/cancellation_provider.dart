import 'package:flutter/foundation.dart';
import 'package:chalo_chaly/services/cancellation_service.dart';

class CancellationProvider with ChangeNotifier {
  final CancellationService _cancellationService = CancellationService();

  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  /// Cancel a ride post by driver
  Future<bool> cancelRide({
    required String rideId,
    required String driverId,
    required String cancellationReason,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final success = await _cancellationService.cancelRide(
        rideId: rideId,
        driverId: driverId,
        cancellationReason: cancellationReason,
      );

      if (success) {
        _successMessage = 'Ride cancelled successfully';
      } else {
        _errorMessage = 'Failed to cancel ride';
      }

      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _errorMessage = 'Error: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Cancel a booking by passenger
  Future<bool> cancelBooking({
    required String bookingId,
    required String passengerId,
    required String cancellationReason,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final success = await _cancellationService.cancelBooking(
        bookingId: bookingId,
        passengerId: passengerId,
        cancellationReason: cancellationReason,
      );

      if (success) {
        _successMessage = 'Booking cancelled successfully. Seats have been restored.';
      } else {
        _errorMessage = 'Failed to cancel booking';
      }

      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _errorMessage = 'Error: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Cancel a passenger request
  Future<bool> cancelPassengerRequest({
    required String requestId,
    required String passengerId,
    required String cancellationReason,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final success = await _cancellationService.cancelPassengerRequest(
        requestId: requestId,
        passengerId: passengerId,
        cancellationReason: cancellationReason,
      );

      if (success) {
        _successMessage = 'Request cancelled successfully';
      } else {
        _errorMessage = 'Failed to cancel request';
      }

      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _errorMessage = 'Error: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Delete a passenger request permanently
  Future<bool> deletePassengerRequest({
    required String requestId,
    required String passengerId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final success = await _cancellationService.deletePassengerRequest(
        requestId: requestId,
        passengerId: passengerId,
      );

      if (success) {
        _successMessage = 'Request deleted successfully';
      } else {
        _errorMessage = 'Failed to delete request';
      }

      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _errorMessage = 'Error: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Clear messages
  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Clear success
  void clearSuccess() {
    _successMessage = null;
    notifyListeners();
  }
}
