import 'package:chalo_chaly/database/database_helper.dart';
import 'package:chalo_chaly/models/trip_model.dart';
import 'package:chalo_chaly/services/notification_service.dart';
import 'package:chalo_chaly/services/activity_log_service.dart';
import 'package:chalo_chaly/services/ride_history_service.dart';
import 'package:chalo_chaly/services/statistics_service.dart';
import 'package:uuid/uuid.dart';

class TripService {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final NotificationService _notificationService = NotificationService();
  final ActivityLogService _activityLogService = ActivityLogService();
  final RideHistoryService _rideHistoryService = RideHistoryService();
  final StatisticsService _statisticsService = StatisticsService();
  static const uuid = Uuid();

  // Create a trip from a confirmed booking
  Future<Map<String, dynamic>> createTrip({
    required String bookingId,
    required String driverId,
    required String passengerId,
    required String route,
    required String travelDate,
    required String travelTime,
  }) async {
    try {
      // Check if trip already exists for this booking
      final existingTrip = await _databaseHelper.getTripByBooking(bookingId);
      if (existingTrip != null) {
        return {
          'success': false,
          'message': 'Trip already exists for this booking',
        };
      }

      final trip = Trip(
        id: uuid.v4(),
        bookingId: bookingId,
        driverId: driverId,
        passengerId: passengerId,
        status: 'upcoming',
        route: route,
        travelDate: travelDate,
        travelTime: travelTime,
      );

      await _databaseHelper.insertTrip(trip);

      return {
        'success': true,
        'message': 'Trip created successfully',
        'trip': trip,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to create trip: ${e.toString()}',
      };
    }
  }

  // Start a trip
  Future<Map<String, dynamic>> startTrip({
    required String tripId,
    required String driverName,
  }) async {
    try {
      final trip = await _databaseHelper.getTripById(tripId);
      if (trip == null) {
        return {
          'success': false,
          'message': 'Trip not found',
        };
      }

      if (!trip.isUpcoming) {
        return {
          'success': false,
          'message': 'Trip is not in upcoming status',
        };
      }

      final updatedTrip = trip.copyWith(
        status: 'in_progress',
        startedAt: DateTime.now(),
      );

      await _databaseHelper.updateTrip(updatedTrip);

      // Log activity
      await _activityLogService.logTripStarted(
        userId: trip.driverId,
        tripId: tripId,
        route: trip.route ?? '',
      );

      // Send notification to passenger
      await _notificationService.createNotification(
        userId: trip.passengerId,
        title: 'Trip Started',
        message: '$driverName has started the trip to ${trip.route}',
        type: 'trip_started',
        relatedId: tripId,
        metadata: {
          'trip_id': tripId,
          'driver_name': driverName,
          'route': trip.route,
        },
      );

      return {
        'success': true,
        'message': 'Trip started successfully',
        'trip': updatedTrip,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to start trip: ${e.toString()}',
      };
    }
  }

  // Complete a trip
  Future<Map<String, dynamic>> completeTrip({
    required String tripId,
    required String driverName,
  }) async {
    try {
      final trip = await _databaseHelper.getTripById(tripId);
      if (trip == null) {
        return {
          'success': false,
          'message': 'Trip not found',
        };
      }

      if (!trip.isInProgress) {
        return {
          'success': false,
          'message': 'Trip is not in progress',
        };
      }

      final updatedTrip = trip.copyWith(
        status: 'completed',
        completedAt: DateTime.now(),
      );

      await _databaseHelper.updateTrip(updatedTrip);

      // Update booking status to completed
      final booking = await _databaseHelper.getBookingById(trip.bookingId);
      if (booking != null) {
        await _databaseHelper.updateBooking(
          booking.copyWith(
            status: 'completed',
            completedAt: DateTime.now(),
          ),
        );

        // Create ride history entry
        await _rideHistoryService.createHistoryFromTrip(tripId: tripId);

        // Get ride post details for fare calculation
        final ridePost = booking.ridePostId != null 
          ? await _databaseHelper.getRidePostById(booking.ridePostId!)
          : null;

        final fareAmount = ridePost != null 
          ? ridePost.farePerSeat * booking.requestedSeats
          : 0;

        // Get ratings if available
        final driverRating = await _databaseHelper.getRatingByBooking(
          booking.id ?? '',
          booking.passengerId,
        );
        
        final passengerRating = await _databaseHelper.getRatingByBooking(
          booking.id ?? '',
          booking.driverId,
        );

        // Update driver statistics
        await _statisticsService.updateDriverStatsOnTripComplete(
          driverId: trip.driverId,
          seatsBooked: booking.requestedSeats,
          fareAmount: fareAmount,
          rating: driverRating?.rating.toDouble(),
        );

        // Update passenger statistics
        await _statisticsService.updatePassengerStatsOnTripComplete(
          passengerId: trip.passengerId,
          rating: passengerRating?.rating.toDouble(),
        );
      }

      // Increment completed trips for both driver and passenger
      await _databaseHelper.incrementCompletedTrips(trip.driverId);
      await _databaseHelper.incrementCompletedTrips(trip.passengerId);

      // Log activity
      await _activityLogService.logTripCompleted(
        userId: trip.driverId,
        tripId: tripId,
        route: trip.route ?? '',
      );

      // Send notification to passenger
      await _notificationService.createNotification(
        userId: trip.passengerId,
        title: 'Trip Completed',
        message: '$driverName has completed the trip. Please rate your experience.',
        type: 'trip_completed',
        relatedId: tripId,
        metadata: {
          'trip_id': tripId,
          'booking_id': trip.bookingId,
          'driver_name': driverName,
          'route': trip.route,
        },
      );

      // Send notification to driver
      await _notificationService.createNotification(
        userId: trip.driverId,
        title: 'Trip Completed',
        message: 'Trip completed successfully. Please rate your passenger.',
        type: 'trip_completed',
        relatedId: tripId,
        metadata: {
          'trip_id': tripId,
          'booking_id': trip.bookingId,
          'route': trip.route,
        },
      );

      return {
        'success': true,
        'message': 'Trip completed successfully',
        'trip': updatedTrip,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to complete trip: ${e.toString()}',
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
    try {
      final trip = await _databaseHelper.getTripById(tripId);
      if (trip == null) {
        return {
          'success': false,
          'message': 'Trip not found',
        };
      }

      if (trip.isCompleted || trip.isCancelled) {
        return {
          'success': false,
          'message': 'Trip is already ${trip.status}',
        };
      }

      final updatedTrip = trip.copyWith(
        status: 'cancelled',
        cancelledAt: DateTime.now(),
        cancelledBy: cancelledBy,
        cancellationReason: cancellationReason,
      );

      await _databaseHelper.updateTrip(updatedTrip);

      // Update booking status to cancelled
      final booking = await _databaseHelper.getBookingById(trip.bookingId);
      if (booking != null) {
        await _databaseHelper.updateBooking(
          booking.copyWith(status: 'cancelled'),
        );

        // Update statistics for cancellation
        await _statisticsService.updateDriverStatsOnTripCancel(
          driverId: trip.driverId,
        );

        await _statisticsService.updatePassengerStatsOnTripCancel(
          passengerId: trip.passengerId,
        );

        // Restore seats if ride post booking
        if (booking.ridePostId != null) {
          final ridePost = await _databaseHelper.getRidePostById(booking.ridePostId!);
          if (ridePost != null) {
            final restoredSeats = ridePost.availableSeats + booking.requestedSeats;
            await _databaseHelper.updateRidePost(
              ridePost.copyWith(
                availableSeats: restoredSeats,
                status: 'active',
              ),
            );
          }
        }
      }

      // Log activity
      await _activityLogService.logBookingCancelled(
        userId: cancelledBy,
        bookingId: trip.bookingId,
        route: trip.route ?? '',
        reason: cancellationReason,
      );

      // Send notification to the other party
      final notifyUserId = cancelledBy == trip.driverId 
          ? trip.passengerId 
          : trip.driverId;

      await _notificationService.createNotification(
        userId: notifyUserId,
        title: 'Trip Cancelled',
        message: '$cancellerName cancelled the trip. Reason: $cancellationReason',
        type: 'trip_cancelled',
        relatedId: tripId,
        metadata: {
          'trip_id': tripId,
          'cancelled_by': cancelledBy,
          'cancellation_reason': cancellationReason,
          'canceller_name': cancellerName,
        },
      );

      return {
        'success': true,
        'message': 'Trip cancelled successfully',
        'trip': updatedTrip,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to cancel trip: ${e.toString()}',
      };
    }
  }

  // Get trip by ID
  Future<Trip?> getTripById(String tripId) async {
    try {
      return await _databaseHelper.getTripById(tripId);
    } catch (e) {
      return null;
    }
  }

  // Get trip by booking ID
  Future<Trip?> getTripByBooking(String bookingId) async {
    try {
      return await _databaseHelper.getTripByBooking(bookingId);
    } catch (e) {
      return null;
    }
  }

  // Get all trips for a user
  Future<List<Trip>> getUserTrips(String userId, bool isDriver) async {
    try {
      if (isDriver) {
        return await _databaseHelper.getTripsByDriver(userId);
      } else {
        return await _databaseHelper.getTripsByPassenger(userId);
      }
    } catch (e) {
      return [];
    }
  }

  // Get upcoming trips
  Future<List<Trip>> getUpcomingTrips(String userId, bool isDriver) async {
    try {
      if (isDriver) {
        return await _databaseHelper.getUpcomingTripsByDriver(userId);
      } else {
        return await _databaseHelper.getUpcomingTripsByPassenger(userId);
      }
    } catch (e) {
      return [];
    }
  }

  // Get in-progress trips
  Future<List<Trip>> getInProgressTrips(String userId, bool isDriver) async {
    try {
      if (isDriver) {
        return await _databaseHelper.getInProgressTripsByDriver(userId);
      } else {
        return await _databaseHelper.getInProgressTripsByPassenger(userId);
      }
    } catch (e) {
      return [];
    }
  }

  // Get completed trips
  Future<List<Trip>> getCompletedTrips(String userId, bool isDriver) async {
    try {
      if (isDriver) {
        return await _databaseHelper.getCompletedTripsByDriver(userId);
      } else {
        return await _databaseHelper.getCompletedTripsByPassenger(userId);
      }
    } catch (e) {
      return [];
    }
  }

  // Get cancelled trips
  Future<List<Trip>> getCancelledTrips(String userId, bool isDriver) async {
    try {
      if (isDriver) {
        return await _databaseHelper.getCancelledTripsByDriver(userId);
      } else {
        return await _databaseHelper.getCancelledTripsByPassenger(userId);
      }
    } catch (e) {
      return [];
    }
  }
}
