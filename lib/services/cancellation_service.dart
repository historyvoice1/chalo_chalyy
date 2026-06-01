import 'package:chalo_chaly/database/database_helper.dart';
import 'package:chalo_chaly/models/ride_post_model.dart';
import 'package:chalo_chaly/models/booking_model.dart';
import 'package:chalo_chaly/models/passenger_request_model.dart';
import 'package:chalo_chaly/models/notification_model.dart';
import 'package:chalo_chaly/models/activity_log_model.dart';
import 'package:uuid/uuid.dart';

class CancellationService {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final Uuid _uuid = const Uuid();

  /// Cancel a ride post by driver
  /// Returns true if successful, false otherwise
  Future<bool> cancelRide({
    required String rideId,
    required String driverId,
    required String cancellationReason,
  }) async {
    try {
      // Get the ride post
      final ride = await _dbHelper.getRidePostById(rideId);
      if (ride == null) {
        throw Exception('Ride not found');
      }

      // Verify driver owns this ride
      if (ride.driverId != driverId) {
        throw Exception('Unauthorized: You do not own this ride');
      }

      // Check if ride is already cancelled or completed
      if (ride.status == 'cancelled' || ride.status == 'completed') {
        throw Exception('Ride is already ${ride.status}');
      }

      // Get all confirmed bookings for this ride
      final bookings = await _dbHelper.getBookingsByRidePost(rideId);
      final confirmedBookings = bookings.where((b) => 
        b.status == 'confirmed' || b.status == 'accepted'
      ).toList();

      // Cancel all confirmed bookings
      for (var booking in confirmedBookings) {
        await _cancelBookingInternal(
          booking: booking,
          cancellationReason: cancellationReason,
          cancelledBy: 'driver',
        );

        // Get driver name
        final driver = await _dbHelper.getUserById(ride.driverId);
        final driverName = driver?.fullName ?? 'Driver';

        // Notify passenger
        await _notifyPassengerOfRideCancellation(
          booking: booking,
          driverName: driverName,
          cancellationReason: cancellationReason,
        );
      }

      // Update ride status to cancelled
      final updatedRide = ride.copyWith(status: 'cancelled');
      await _dbHelper.updateRidePost(updatedRide);

      // Log activity
      await _logActivity(
        userId: driverId,
        actionType: ActivityTypes.rideCancelled,
        actionDetails: 'Cancelled ride from ${ride.fromCity} to ${ride.toCity}',
        relatedId: rideId,
        metadata: {
          'reason': cancellationReason,
          'affected_bookings': confirmedBookings.length,
        },
      );

      return true;
    } catch (e) {
      print('Error cancelling ride: $e');
      return false;
    }
  }

  /// Cancel a booking by passenger
  /// Returns true if successful, false otherwise
  Future<bool> cancelBooking({
    required String bookingId,
    required String passengerId,
    required String cancellationReason,
  }) async {
    try {
      // Get the booking
      final booking = await _dbHelper.getBookingById(bookingId);
      if (booking == null) {
        throw Exception('Booking not found');
      }

      // Verify passenger owns this booking
      if (booking.passengerId != passengerId) {
        throw Exception('Unauthorized: You do not own this booking');
      }

      // Check if booking is already cancelled or completed
      if (booking.status == 'cancelled' || booking.status == 'completed') {
        throw Exception('Booking is already ${booking.status}');
      }

      // Cancel the booking
      await _cancelBookingInternal(
        booking: booking,
        cancellationReason: cancellationReason,
        cancelledBy: 'passenger',
      );

      // Restore seats if booking was confirmed
      if (booking.status == 'confirmed' || booking.status == 'accepted') {
        await _restoreSeats(
          ridePostId: booking.ridePostId,
          seatsToRestore: booking.requestedSeats,
        );
      }

      // Notify driver
      await _notifyDriverOfBookingCancellation(
        booking: booking,
        passengerName: booking.passengerName ?? 'Passenger',
        cancellationReason: cancellationReason,
      );

      // Log activity
      await _logActivity(
        userId: passengerId,
        actionType: ActivityTypes.bookingCancelled,
        actionDetails: 'Cancelled booking for ${booking.route}',
        relatedId: bookingId,
        metadata: {
          'reason': cancellationReason,
          'seats_restored': booking.requestedSeats,
        },
      );

      return true;
    } catch (e) {
      print('Error cancelling booking: $e');
      return false;
    }
  }

  /// Cancel a passenger request
  /// Returns true if successful, false otherwise
  Future<bool> cancelPassengerRequest({
    required String requestId,
    required String passengerId,
    required String cancellationReason,
  }) async {
    try {
      // Get the passenger request
      final request = await _dbHelper.getPassengerRequestById(requestId);
      if (request == null) {
        throw Exception('Request not found');
      }

      // Verify passenger owns this request
      if (request.passengerId != passengerId) {
        throw Exception('Unauthorized: You do not own this request');
      }

      // Check if request is already cancelled
      if (request.status == 'cancelled') {
        throw Exception('Request is already cancelled');
      }

      // Get all bookings related to this request
      final bookings = await _dbHelper.getBookingsByPassengerRequest(requestId);
      
      // Get passenger name
      final passenger = await _dbHelper.getUserById(request.passengerId);
      final passengerName = passenger?.fullName ?? 'Passenger';
      
      // Notify drivers who have accepted offers
      for (var booking in bookings) {
        if (booking.status == 'accepted' || booking.status == 'confirmed') {
          await _notifyDriverOfRequestCancellation(
            booking: booking,
            passengerName: passengerName,
            cancellationReason: cancellationReason,
          );
        }
      }

      // Update request status to cancelled
      final updatedRequest = request.copyWith(status: 'cancelled');
      await _dbHelper.updatePassengerRequest(updatedRequest);

      // Log activity
      await _logActivity(
        userId: passengerId,
        actionType: ActivityTypes.requestCancelled,
        actionDetails: 'Cancelled request from ${request.fromCity} to ${request.toCity}',
        relatedId: requestId,
        metadata: {
          'reason': cancellationReason,
          'affected_bookings': bookings.length,
        },
      );

      return true;
    } catch (e) {
      print('Error cancelling passenger request: $e');
      return false;
    }
  }

  /// Delete a passenger request permanently
  /// Returns true if successful, false otherwise
  Future<bool> deletePassengerRequest({
    required String requestId,
    required String passengerId,
  }) async {
    try {
      // Get the passenger request
      final request = await _dbHelper.getPassengerRequestById(requestId);
      if (request == null) {
        throw Exception('Request not found');
      }

      // Verify passenger owns this request
      if (request.passengerId != passengerId) {
        throw Exception('Unauthorized: You do not own this request');
      }

      // Check if there are any confirmed bookings
      final bookings = await _dbHelper.getBookingsByPassengerRequest(requestId);
      final hasConfirmedBookings = bookings.any((b) => 
        b.status == 'confirmed' || b.status == 'accepted'
      );

      if (hasConfirmedBookings) {
        throw Exception('Cannot delete request with confirmed bookings. Please cancel first.');
      }

      // Delete the request
      await _dbHelper.deletePassengerRequest(requestId);

      return true;
    } catch (e) {
      print('Error deleting passenger request: $e');
      return false;
    }
  }

  /// Internal method to cancel a booking
  Future<void> _cancelBookingInternal({
    required Booking booking,
    required String cancellationReason,
    required String cancelledBy,
  }) async {
    final updatedBooking = booking.copyWith(
      status: 'cancelled',
    );
    await _dbHelper.updateBooking(updatedBooking);

    // Update trip if exists
    final trip = await _dbHelper.getTripByBookingId(booking.id ?? '');
    if (trip != null) {
      final updatedTrip = trip.copyWith(
        status: 'cancelled',
        cancelledAt: DateTime.now(),
        cancellationReason: cancellationReason,
        cancelledBy: cancelledBy,
      );
      await _dbHelper.updateTrip(updatedTrip);
    }
  }

  /// Restore seats to a ride post
  Future<void> _restoreSeats({
    required String? ridePostId,
    required int seatsToRestore,
  }) async {
    if (ridePostId == null) return;

    final ride = await _dbHelper.getRidePostById(ridePostId);
    if (ride == null) return;

    final updatedRide = ride.copyWith(
      availableSeats: ride.availableSeats + seatsToRestore,
      status: 'active', // Reopen ride if it was full
    );
    await _dbHelper.updateRidePost(updatedRide);

    // Notify that seats are restored
    await _notifySeatsRestored(
      driverId: ride.driverId,
      seatsRestored: seatsToRestore,
      route: '${ride.fromCity} → ${ride.toCity}',
    );
  }

  /// Notify passenger of ride cancellation
  Future<void> _notifyPassengerOfRideCancellation({
    required Booking booking,
    required String driverName,
    required String cancellationReason,
  }) async {
    final notification = NotificationModel(
      id: _uuid.v4(),
      userId: booking.passengerId,
      title: 'Ride Cancelled',
      message: '$driverName has cancelled the ride for ${booking.route}. Reason: $cancellationReason',
      type: 'ride_cancelled',
      isRead: false,
      createdAt: DateTime.now(),
      relatedId: booking.ridePostId,
    );
    await _dbHelper.insertNotification(notification);
  }

  /// Notify driver of booking cancellation
  Future<void> _notifyDriverOfBookingCancellation({
    required Booking booking,
    required String passengerName,
    required String cancellationReason,
  }) async {
    final notification = NotificationModel(
      id: _uuid.v4(),
      userId: booking.driverId,
      title: 'Booking Cancelled',
      message: '$passengerName has cancelled their booking for ${booking.route}. Reason: $cancellationReason. ${booking.requestedSeats} seat(s) restored.',
      type: 'booking_cancelled',
      isRead: false,
      createdAt: DateTime.now(),
      relatedId: booking.id,
    );
    await _dbHelper.insertNotification(notification);
  }

  /// Notify driver of request cancellation
  Future<void> _notifyDriverOfRequestCancellation({
    required Booking booking,
    required String passengerName,
    required String cancellationReason,
  }) async {
    final notification = NotificationModel(
      id: _uuid.v4(),
      userId: booking.driverId,
      title: 'Passenger Request Cancelled',
      message: '$passengerName has cancelled their travel request. Reason: $cancellationReason',
      type: 'request_cancelled',
      isRead: false,
      createdAt: DateTime.now(),
      relatedId: booking.passengerRequestId,
    );
    await _dbHelper.insertNotification(notification);
  }

  /// Notify driver that seats are restored
  Future<void> _notifySeatsRestored({
    required String driverId,
    required int seatsRestored,
    required String route,
  }) async {
    final notification = NotificationModel(
      id: _uuid.v4(),
      userId: driverId,
      title: 'Seats Restored',
      message: '$seatsRestored seat(s) have been restored to your ride: $route. Your ride is now available for booking.',
      type: 'seats_restored',
      isRead: false,
      createdAt: DateTime.now(),
    );
    await _dbHelper.insertNotification(notification);
  }

  /// Log activity
  Future<void> _logActivity({
    required String userId,
    required String actionType,
    required String actionDetails,
    String? relatedId,
    Map<String, dynamic>? metadata,
  }) async {
    final activityLog = ActivityLog(
      id: _uuid.v4(),
      userId: userId,
      actionType: actionType,
      actionDetails: actionDetails,
      createdAt: DateTime.now(),
      relatedId: relatedId,
      metadata: metadata,
    );
    await _dbHelper.insertActivityLog(activityLog);
  }
}
