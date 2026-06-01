import 'package:chalo_chaly/database/database_helper.dart';
import 'package:chalo_chaly/models/booking_model.dart';
import 'package:chalo_chaly/models/ride_post_model.dart';
import 'package:chalo_chaly/models/passenger_request_model.dart';
import 'package:chalo_chaly/models/user_model.dart';
import 'package:chalo_chaly/services/notification_service.dart';
import 'package:chalo_chaly/services/activity_log_service.dart';
import 'package:uuid/uuid.dart';

class BookingService {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final NotificationService _notificationService = NotificationService();
  final ActivityLogService _activityLogService = ActivityLogService();
  static const uuid = Uuid();

  // Passenger requests a seat from driver's ride post
  Future<Map<String, dynamic>> requestSeat({
    required String passengerId,
    required String driverId,
    required String ridePostId,
    required int requestedSeats,
    required String passengerName,
    required String route,
  }) async {
    try {
      // Check if ride post exists and has enough seats
      final ridePost = await _databaseHelper.getRidePostById(ridePostId);
      if (ridePost == null) {
        return {
          'success': false,
          'message': 'Ride post not found',
        };
      }

      if (ridePost.availableSeats < requestedSeats) {
        return {
          'success': false,
          'message': 'Not enough seats available',
        };
      }

      // Check if passenger already has a pending/accepted booking for this ride
      final existingBooking = await _databaseHelper.getBookingByRideAndPassenger(
        ridePostId,
        passengerId,
      );

      if (existingBooking != null && 
          (existingBooking.isPending || existingBooking.isAccepted)) {
        return {
          'success': false,
          'message': 'You already have a booking request for this ride',
        };
      }

      final booking = Booking(
        id: uuid.v4(),
        driverId: driverId,
        passengerId: passengerId,
        ridePostId: ridePostId,
        requestedSeats: requestedSeats,
        status: 'pending',
        createdAt: DateTime.now(),
        route: route,
      );

      await _databaseHelper.insertBooking(booking);

      // Log activity
      await _activityLogService.logBookingCreated(
        passengerId: passengerId,
        bookingId: booking.id ?? '',
        route: route,
      );

      // Send notification to driver
      await _notificationService.createNotification(
        userId: driverId,
        title: 'New Booking Request',
        message: '$passengerName requested $requestedSeats seat(s) for $route',
        type: 'booking_request',
        relatedId: booking.id,
        metadata: {
          'booking_id': booking.id,
          'passenger_name': passengerName,
          'requested_seats': requestedSeats,
          'route': route,
        },
      );

      return {
        'success': true,
        'message': 'Booking request sent successfully',
        'booking': booking,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to request seat: ${e.toString()}',
      };
    }
  }

  // Driver offers ride to passenger's request
  Future<Map<String, dynamic>> offerRide({
    required String driverId,
    required String passengerId,
    required String passengerRequestId,
    required int requestedSeats,
    required String driverName,
    required String route,
  }) async {
    try {
      // Check if passenger request exists
      final passengerRequest = await _databaseHelper.getPassengerRequestById(passengerRequestId);
      if (passengerRequest == null) {
        return {
          'success': false,
          'message': 'Passenger request not found',
        };
      }

      // Check if driver already has a pending/accepted booking for this request
      final existingBooking = await _databaseHelper.getBookingByRequestAndDriver(
        passengerRequestId,
        driverId,
      );

      if (existingBooking != null && 
          (existingBooking.isPending || existingBooking.isAccepted)) {
        return {
          'success': false,
          'message': 'You already have a booking offer for this request',
        };
      }

      final booking = Booking(
        id: uuid.v4(),
        driverId: driverId,
        passengerId: passengerId,
        passengerRequestId: passengerRequestId,
        requestedSeats: requestedSeats,
        status: 'pending',
        createdAt: DateTime.now(),
        route: route,
      );

      await _databaseHelper.insertBooking(booking);

      // Send notification to passenger
      await _notificationService.createNotification(
        userId: passengerId,
        title: 'New Ride Offer',
        message: '$driverName offered a ride for $route',
        type: 'ride_offer',
        relatedId: booking.id,
        metadata: {
          'booking_id': booking.id,
          'driver_name': driverName,
          'route': route,
        },
      );

      return {
        'success': true,
        'message': 'Ride offer sent successfully',
        'booking': booking,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to offer ride: ${e.toString()}',
      };
    }
  }

  // Driver accepts passenger's booking request
  Future<Map<String, dynamic>> acceptBooking({
    required String bookingId,
    required String driverName,
  }) async {
    try {
      final booking = await _databaseHelper.getBookingById(bookingId);
      if (booking == null) {
        return {
          'success': false,
          'message': 'Booking not found',
        };
      }

      if (!booking.isPending) {
        return {
          'success': false,
          'message': 'Booking is not in pending status',
        };
      }

      // Update booking status to accepted
      final updatedBooking = booking.copyWith(
        status: 'accepted',
        acceptedAt: DateTime.now(),
      );

      await _databaseHelper.updateBooking(updatedBooking);

      // Send notification to passenger for confirmation
      await _notificationService.createNotification(
        userId: booking.passengerId,
        title: 'Booking Accepted',
        message: '$driverName accepted your booking request. Please confirm to complete the booking.',
        type: 'booking_accepted',
        relatedId: bookingId,
        metadata: {
          'booking_id': bookingId,
          'driver_name': driverName,
        },
      );

      return {
        'success': true,
        'message': 'Booking accepted. Waiting for passenger confirmation.',
        'booking': updatedBooking,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to accept booking: ${e.toString()}',
      };
    }
  }

  // Driver rejects passenger's booking request
  Future<Map<String, dynamic>> rejectBooking({
    required String bookingId,
    required String driverName,
  }) async {
    try {
      final booking = await _databaseHelper.getBookingById(bookingId);
      if (booking == null) {
        return {
          'success': false,
          'message': 'Booking not found',
        };
      }

      // Update booking status to rejected
      final updatedBooking = booking.copyWith(
        status: 'rejected',
      );

      await _databaseHelper.updateBooking(updatedBooking);

      // Send notification to passenger
      await _notificationService.createNotification(
        userId: booking.passengerId,
        title: 'Booking Rejected',
        message: '$driverName rejected your booking request.',
        type: 'booking_rejected',
        relatedId: bookingId,
        metadata: {
          'booking_id': bookingId,
          'driver_name': driverName,
        },
      );

      return {
        'success': true,
        'message': 'Booking rejected',
        'booking': updatedBooking,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to reject booking: ${e.toString()}',
      };
    }
  }

  // Passenger confirms the booking (double confirmation)
  Future<Map<String, dynamic>> confirmBooking({
    required String bookingId,
    required String passengerName,
  }) async {
    try {
      final booking = await _databaseHelper.getBookingById(bookingId);
      if (booking == null) {
        return {
          'success': false,
          'message': 'Booking not found',
        };
      }

      if (!booking.isAccepted) {
        return {
          'success': false,
          'message': 'Booking must be accepted by driver first',
        };
      }

      // Get driver and passenger details
      final driver = await _databaseHelper.getUserById(booking.driverId);
      final passenger = await _databaseHelper.getUserById(booking.passengerId);

      if (driver == null || passenger == null) {
        return {
          'success': false,
          'message': 'User details not found',
        };
      }

      // Update booking status to confirmed
      final updatedBooking = booking.copyWith(
        status: 'confirmed',
        confirmedAt: DateTime.now(),
        driverName: driver.fullName,
        passengerName: passenger.fullName,
        driverMobile: driver.mobileNumber,
        passengerMobile: passenger.mobileNumber,
      );

      await _databaseHelper.updateBooking(updatedBooking);

      // Log activity
      await _activityLogService.logBookingConfirmed(
        driverId: booking.driverId,
        bookingId: bookingId,
        route: booking.route ?? '',
      );

      // Reduce available seats if this is a ride post booking
      if (booking.ridePostId != null) {
        final ridePost = await _databaseHelper.getRidePostById(booking.ridePostId!);
        if (ridePost != null) {
          final newSeats = ridePost.availableSeats - booking.requestedSeats;
          final updatedRidePost = ridePost.copyWith(
            availableSeats: newSeats,
            status: newSeats == 0 ? 'full' : 'active',
          );
          await _databaseHelper.updateRidePost(updatedRidePost);

          // If ride is full, notify driver with all passenger contacts
          if (newSeats == 0) {
            await _handleFullRide(booking.ridePostId!, booking.driverId);
          }
        }
      }

      // Delete passenger request if this is a passenger request booking
      if (booking.passengerRequestId != null) {
        // Schedule deletion after 5 minutes
        Future.delayed(const Duration(minutes: 5), () async {
          await _databaseHelper.deletePassengerRequest(booking.passengerRequestId!);
        });
      }

      // Send notification to driver
      await _notificationService.createNotification(
        userId: booking.driverId,
        title: 'Passenger Confirmed',
        message: '$passengerName confirmed the booking.',
        type: 'passenger_confirmed',
        relatedId: bookingId,
        metadata: {
          'booking_id': bookingId,
          'passenger_name': passengerName,
          'passenger_mobile': passenger.mobileNumber,
        },
      );

      return {
        'success': true,
        'message': 'Booking confirmed successfully',
        'booking': updatedBooking,
        'driver_name': driver.fullName,
        'driver_mobile': driver.mobileNumber,
        'passenger_name': passenger.fullName,
        'passenger_mobile': passenger.mobileNumber,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to confirm booking: ${e.toString()}',
      };
    }
  }

  // Passenger cancels the booking
  Future<Map<String, dynamic>> cancelBooking({
    required String bookingId,
    required String passengerName,
  }) async {
    try {
      final booking = await _databaseHelper.getBookingById(bookingId);
      if (booking == null) {
        return {
          'success': false,
          'message': 'Booking not found',
        };
      }

      // Update booking status to cancelled
      final updatedBooking = booking.copyWith(
        status: 'cancelled',
      );

      await _databaseHelper.updateBooking(updatedBooking);

      // Send notification to driver
      await _notificationService.createNotification(
        userId: booking.driverId,
        title: 'Booking Cancelled',
        message: '$passengerName cancelled the booking.',
        type: 'booking_cancelled',
        relatedId: bookingId,
        metadata: {
          'booking_id': bookingId,
          'passenger_name': passengerName,
        },
      );

      return {
        'success': true,
        'message': 'Booking cancelled',
        'booking': updatedBooking,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to cancel booking: ${e.toString()}',
      };
    }
  }

  // Handle full ride - notify driver with all passenger contacts
  Future<void> _handleFullRide(String ridePostId, String driverId) async {
    try {
      // Get all confirmed bookings for this ride
      final bookings = await _databaseHelper.getConfirmedBookingsByRide(ridePostId);
      
      if (bookings.isEmpty) return;

      // Build passenger list
      final passengerList = bookings.map((b) => 
        '${b.passengerName}: ${b.passengerMobile}'
      ).join('\n');

      // Send notification to driver
      await _notificationService.createNotification(
        userId: driverId,
        title: 'Ride Fully Booked',
        message: 'All seats have been successfully booked. Passenger contacts:\n$passengerList',
        type: 'ride_full',
        relatedId: ridePostId,
        metadata: {
          'ride_post_id': ridePostId,
          'passenger_count': bookings.length,
          'passengers': bookings.map((b) => {
            'name': b.passengerName,
            'mobile': b.passengerMobile,
          }).toList(),
        },
      );

      // Schedule ride post deletion after 5 minutes
      Future.delayed(const Duration(minutes: 5), () async {
        final ridePost = await _databaseHelper.getRidePostById(ridePostId);
        if (ridePost != null && ridePost.status == 'full') {
          await _databaseHelper.updateRidePost(
            ridePost.copyWith(status: 'completed'),
          );
        }
      });
    } catch (e) {
      print('Error handling full ride: $e');
    }
  }

  // Get bookings for driver (incoming requests)
  Future<List<Booking>> getDriverBookings(String driverId) async {
    try {
      return await _databaseHelper.getBookingsByDriver(driverId);
    } catch (e) {
      return [];
    }
  }

  // Get bookings for passenger (outgoing requests)
  Future<List<Booking>> getPassengerBookings(String passengerId) async {
    try {
      return await _databaseHelper.getBookingsByPassenger(passengerId);
    } catch (e) {
      return [];
    }
  }

  // Get pending bookings for driver
  Future<List<Booking>> getPendingDriverBookings(String driverId) async {
    try {
      return await _databaseHelper.getPendingBookingsByDriver(driverId);
    } catch (e) {
      return [];
    }
  }

  // Get accepted bookings waiting for passenger confirmation
  Future<List<Booking>> getAcceptedPassengerBookings(String passengerId) async {
    try {
      return await _databaseHelper.getAcceptedBookingsByPassenger(passengerId);
    } catch (e) {
      return [];
    }
  }

  // Get confirmed bookings
  Future<List<Booking>> getConfirmedBookings(String userId, bool isDriver) async {
    try {
      if (isDriver) {
        return await _databaseHelper.getConfirmedBookingsByDriver(userId);
      } else {
        return await _databaseHelper.getConfirmedBookingsByPassenger(userId);
      }
    } catch (e) {
      return [];
    }
  }

  // Get booking by ID
  Future<Booking?> getBookingById(String bookingId) async {
    try {
      return await _databaseHelper.getBookingById(bookingId);
    } catch (e) {
      return null;
    }
  }
}
