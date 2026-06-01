import 'package:chalo_chaly/database/database_helper.dart';
import 'package:chalo_chaly/models/notification_model.dart';
import 'package:uuid/uuid.dart';

class NotificationService {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  static const uuid = Uuid();

  // Create and store a notification
  Future<Map<String, dynamic>> createNotification({
    required String userId,
    required String title,
    required String message,
    required String type,
    String? relatedId,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final notification = NotificationModel(
        id: uuid.v4(),
        userId: userId,
        title: title,
        message: message,
        type: type,
        isRead: false,
        createdAt: DateTime.now(),
        relatedId: relatedId,
        metadata: metadata,
      );

      await _databaseHelper.insertNotification(notification);

      return {
        'success': true,
        'message': 'Notification created',
        'notification': notification,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to create notification: ${e.toString()}',
      };
    }
  }

  // Get all notifications for a user
  Future<List<NotificationModel>> getNotifications(String userId) async {
    try {
      return await _databaseHelper.getNotificationsByUserId(userId);
    } catch (e) {
      return [];
    }
  }

  // Get unread notifications
  Future<List<NotificationModel>> getUnreadNotifications(String userId) async {
    try {
      return await _databaseHelper.getUnreadNotifications(userId);
    } catch (e) {
      return [];
    }
  }

  // Mark notification as read
  Future<bool> markAsRead(String notificationId) async {
    try {
      final result = await _databaseHelper.markNotificationAsRead(notificationId);
      return result > 0;
    } catch (e) {
      return false;
    }
  }

  // Mark all notifications as read
  Future<bool> markAllAsRead(String userId) async {
    try {
      final result = await _databaseHelper.markAllNotificationsAsRead(userId);
      return result > 0;
    } catch (e) {
      return false;
    }
  }

  // Delete notification
  Future<bool> deleteNotification(String notificationId) async {
    try {
      final result = await _databaseHelper.deleteNotification(notificationId);
      return result > 0;
    } catch (e) {
      return false;
    }
  }

  // Create ride request notification (for passenger)
  Future<void> createRideRequestNotification({
    required String driverId,
    required String passengerName,
    required String route,
  }) async {
    await createNotification(
      userId: driverId,
      title: 'New Ride Request',
      message: '$passengerName requested a ride on $route',
      type: 'ride_request',
      metadata: {'passenger_name': passengerName, 'route': route},
    );
  }

  // Create passenger request notification (for driver)
  Future<void> createPassengerRequestNotification({
    required String passengerId,
    required String driverName,
    required String route,
  }) async {
    await createNotification(
      userId: passengerId,
      title: 'New Passenger Request',
      message: '$driverName posted a ride on $route',
      type: 'passenger_request',
      metadata: {'driver_name': driverName, 'route': route},
    );
  }

  // Create ride accepted notification
  Future<void> createRideAcceptedNotification({
    required String userId,
    required String otherUserName,
  }) async {
    await createNotification(
      userId: userId,
      title: 'Ride Accepted',
      message: '$otherUserName accepted your ride request',
      type: 'accepted',
      metadata: {'other_user_name': otherUserName},
    );
  }

  // Create ride rejected notification
  Future<void> createRideRejectedNotification({
    required String userId,
    required String otherUserName,
  }) async {
    await createNotification(
      userId: userId,
      title: 'Ride Rejected',
      message: '$otherUserName rejected your ride request',
      type: 'rejected',
      metadata: {'other_user_name': otherUserName},
    );
  }

  // Create booking confirmed notification
  Future<void> createBookingConfirmedNotification({
    required String userId,
    required String rideDetails,
  }) async {
    await createNotification(
      userId: userId,
      title: 'Booking Confirmed',
      message: 'Your booking is confirmed. $rideDetails',
      type: 'confirmed',
      metadata: {'ride_details': rideDetails},
    );
  }

  // Create trip completed notification
  Future<void> createTripCompletedNotification({
    required String userId,
    required String tripDetails,
  }) async {
    await createNotification(
      userId: userId,
      title: 'Trip Completed',
      message: 'Your trip has been completed. $tripDetails',
      type: 'completed',
      metadata: {'trip_details': tripDetails},
    );
  }

  // Get unread count
  Future<int> getUnreadCount(String userId) async {
    try {
      final unread = await _databaseHelper.getUnreadNotifications(userId);
      return unread.length;
    } catch (e) {
      return 0;
    }
  }
}
