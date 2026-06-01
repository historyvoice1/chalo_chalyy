import 'package:flutter/material.dart';
import 'package:chalo_chaly/models/booking_model.dart';
import 'package:chalo_chaly/services/booking_service.dart';

class BookingProvider extends ChangeNotifier {
  final BookingService _bookingService = BookingService();

  List<Booking> _driverBookings = [];
  List<Booking> _passengerBookings = [];
  List<Booking> _pendingDriverBookings = [];
  List<Booking> _acceptedPassengerBookings = [];
  List<Booking> _confirmedBookings = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<Booking> get driverBookings => _driverBookings;
  List<Booking> get passengerBookings => _passengerBookings;
  List<Booking> get pendingDriverBookings => _pendingDriverBookings;
  List<Booking> get acceptedPassengerBookings => _acceptedPassengerBookings;
  List<Booking> get confirmedBookings => _confirmedBookings;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Request a seat (passenger → driver)
  Future<Map<String, dynamic>> requestSeat({
    required String passengerId,
    required String driverId,
    required String ridePostId,
    required int requestedSeats,
    required String passengerName,
    required String route,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _bookingService.requestSeat(
        passengerId: passengerId,
        driverId: driverId,
        ridePostId: ridePostId,
        requestedSeats: requestedSeats,
        passengerName: passengerName,
        route: route,
      );

      _isLoading = false;
      if (!result['success']) {
        _errorMessage = result['message'];
      }
      notifyListeners();
      return result;
    } catch (e) {
      _errorMessage = 'Failed to request seat: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': _errorMessage,
      };
    }
  }

  // Offer ride (driver → passenger)
  Future<Map<String, dynamic>> offerRide({
    required String driverId,
    required String passengerId,
    required String passengerRequestId,
    required int requestedSeats,
    required String driverName,
    required String route,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _bookingService.offerRide(
        driverId: driverId,
        passengerId: passengerId,
        passengerRequestId: passengerRequestId,
        requestedSeats: requestedSeats,
        driverName: driverName,
        route: route,
      );

      _isLoading = false;
      if (!result['success']) {
        _errorMessage = result['message'];
      }
      notifyListeners();
      return result;
    } catch (e) {
      _errorMessage = 'Failed to offer ride: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': _errorMessage,
      };
    }
  }

  // Accept booking (driver accepts passenger request)
  Future<Map<String, dynamic>> acceptBooking({
    required String bookingId,
    required String driverName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _bookingService.acceptBooking(
        bookingId: bookingId,
        driverName: driverName,
      );

      _isLoading = false;
      if (!result['success']) {
        _errorMessage = result['message'];
      }
      notifyListeners();
      return result;
    } catch (e) {
      _errorMessage = 'Failed to accept booking: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': _errorMessage,
      };
    }
  }

  // Reject booking (driver rejects passenger request)
  Future<Map<String, dynamic>> rejectBooking({
    required String bookingId,
    required String driverName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _bookingService.rejectBooking(
        bookingId: bookingId,
        driverName: driverName,
      );

      _isLoading = false;
      if (!result['success']) {
        _errorMessage = result['message'];
      }
      notifyListeners();
      return result;
    } catch (e) {
      _errorMessage = 'Failed to reject booking: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': _errorMessage,
      };
    }
  }

  // Confirm booking (passenger confirms after driver accepts)
  Future<Map<String, dynamic>> confirmBooking({
    required String bookingId,
    required String passengerName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _bookingService.confirmBooking(
        bookingId: bookingId,
        passengerName: passengerName,
      );

      _isLoading = false;
      if (!result['success']) {
        _errorMessage = result['message'];
      }
      notifyListeners();
      return result;
    } catch (e) {
      _errorMessage = 'Failed to confirm booking: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': _errorMessage,
      };
    }
  }

  // Cancel booking (passenger cancels)
  Future<Map<String, dynamic>> cancelBooking({
    required String bookingId,
    required String passengerName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _bookingService.cancelBooking(
        bookingId: bookingId,
        passengerName: passengerName,
      );

      _isLoading = false;
      if (!result['success']) {
        _errorMessage = result['message'];
      }
      notifyListeners();
      return result;
    } catch (e) {
      _errorMessage = 'Failed to cancel booking: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': _errorMessage,
      };
    }
  }

  // Load driver bookings
  Future<void> loadDriverBookings(String driverId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _driverBookings = await _bookingService.getDriverBookings(driverId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load bookings: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load passenger bookings
  Future<void> loadPassengerBookings(String passengerId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _passengerBookings = await _bookingService.getPassengerBookings(passengerId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load bookings: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load pending driver bookings
  Future<void> loadPendingDriverBookings(String driverId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _pendingDriverBookings = await _bookingService.getPendingDriverBookings(driverId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load pending bookings: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load accepted passenger bookings (waiting for confirmation)
  Future<void> loadAcceptedPassengerBookings(String passengerId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _acceptedPassengerBookings = await _bookingService.getAcceptedPassengerBookings(passengerId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load accepted bookings: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load confirmed bookings
  Future<void> loadConfirmedBookings(String userId, bool isDriver) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _confirmedBookings = await _bookingService.getConfirmedBookings(userId, isDriver);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load confirmed bookings: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get booking by ID
  Future<Booking?> getBookingById(String bookingId) async {
    try {
      return await _bookingService.getBookingById(bookingId);
    } catch (e) {
      _errorMessage = 'Failed to get booking: ${e.toString()}';
      notifyListeners();
      return null;
    }
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
