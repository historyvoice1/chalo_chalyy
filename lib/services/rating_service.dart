import 'package:chalo_chaly/database/database_helper.dart';
import 'package:chalo_chaly/models/rating_model.dart';
import 'package:chalo_chaly/services/notification_service.dart';
import 'package:chalo_chaly/services/activity_log_service.dart';
import 'package:uuid/uuid.dart';

class RatingService {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final NotificationService _notificationService = NotificationService();
  final ActivityLogService _activityLogService = ActivityLogService();
  static const uuid = Uuid();

  // Create a new rating
  Future<Map<String, dynamic>> createRating({
    required String reviewerId,
    required String reviewedUserId,
    required String bookingId,
    required int rating,
    String? review,
    required String reviewerName,
  }) async {
    try {
      // Validate rating
      if (rating < 1 || rating > 5) {
        return {
          'success': false,
          'message': 'Rating must be between 1 and 5',
        };
      }

      // Check if rating already exists for this booking
      final existingRating = await _databaseHelper.getRatingByBooking(
        bookingId,
        reviewerId,
      );

      if (existingRating != null) {
        return {
          'success': false,
          'message': 'You have already rated this trip',
        };
      }

      final ratingModel = Rating(
        id: uuid.v4(),
        reviewerId: reviewerId,
        reviewedUserId: reviewedUserId,
        bookingId: bookingId,
        rating: rating,
        review: review,
        createdAt: DateTime.now(),
      );

      await _databaseHelper.insertRating(ratingModel);

      // Update user's average rating
      await _updateUserAverageRating(reviewedUserId);

      // Get reviewed user name for activity log
      final reviewedUser = await _databaseHelper.getUserById(reviewedUserId);

      // Log activity
      await _activityLogService.logRatingSubmitted(
        reviewerId: reviewerId,
        ratingId: ratingModel.id ?? '',
        reviewedUserName: reviewedUser?.fullName ?? 'User',
        rating: rating,
      );

      // Send notification to reviewed user
      await _notificationService.createNotification(
        userId: reviewedUserId,
        title: 'New Rating Received',
        message: '$reviewerName rated you $rating stars${review != null ? ': "$review"' : ''}',
        type: 'rating_received',
        relatedId: ratingModel.id,
        metadata: {
          'rating_id': ratingModel.id,
          'rating': rating,
          'reviewer_name': reviewerName,
        },
      );

      return {
        'success': true,
        'message': 'Rating submitted successfully',
        'rating': ratingModel,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to submit rating: ${e.toString()}',
      };
    }
  }

  // Update user's average rating
  Future<void> _updateUserAverageRating(String userId) async {
    try {
      final stats = await getRatingStatistics(userId);
      
      // Update user table with new average rating
      final user = await _databaseHelper.getUserById(userId);
      if (user != null) {
        await _databaseHelper.updateUser(
          user.copyWith(rating: stats.averageRating),
        );
      }

      // Update user statistics table
      final userStats = await _databaseHelper.getUserStatistics(userId);
      if (userStats != null) {
        await _databaseHelper.updateUserStatistics(
          userStats.copyWith(averageRating: stats.averageRating),
        );
      }
    } catch (e) {
      print('Error updating average rating: $e');
    }
  }

  // Get all ratings for a user
  Future<List<Rating>> getUserRatings(String userId) async {
    try {
      return await _databaseHelper.getRatingsByUser(userId);
    } catch (e) {
      return [];
    }
  }

  // Get rating statistics for a user
  Future<RatingStatistics> getRatingStatistics(String userId) async {
    try {
      final ratings = await _databaseHelper.getRatingsByUser(userId);
      
      if (ratings.isEmpty) {
        return RatingStatistics(
          userId: userId,
          averageRating: 0.0,
          totalRatings: 0,
        );
      }

      int fiveStars = 0;
      int fourStars = 0;
      int threeStars = 0;
      int twoStars = 0;
      int oneStar = 0;
      double totalRating = 0.0;

      for (var rating in ratings) {
        totalRating += rating.rating;
        switch (rating.rating) {
          case 5:
            fiveStars++;
            break;
          case 4:
            fourStars++;
            break;
          case 3:
            threeStars++;
            break;
          case 2:
            twoStars++;
            break;
          case 1:
            oneStar++;
            break;
        }
      }

      final averageRating = totalRating / ratings.length;

      return RatingStatistics(
        userId: userId,
        averageRating: averageRating,
        totalRatings: ratings.length,
        fiveStars: fiveStars,
        fourStars: fourStars,
        threeStars: threeStars,
        twoStars: twoStars,
        oneStar: oneStar,
      );
    } catch (e) {
      return RatingStatistics(
        userId: userId,
        averageRating: 0.0,
        totalRatings: 0,
      );
    }
  }

  // Get rating for a specific booking
  Future<Rating?> getRatingByBooking(String bookingId, String reviewerId) async {
    try {
      return await _databaseHelper.getRatingByBooking(bookingId, reviewerId);
    } catch (e) {
      return null;
    }
  }

  // Check if user can rate a booking
  Future<bool> canRateBooking(String bookingId, String userId) async {
    try {
      // Check if booking is completed
      final booking = await _databaseHelper.getBookingById(bookingId);
      if (booking == null || !booking.isCompleted) {
        return false;
      }

      // Check if user is part of this booking
      if (booking.driverId != userId && booking.passengerId != userId) {
        return false;
      }

      // Check if user has already rated
      final existingRating = await _databaseHelper.getRatingByBooking(
        bookingId,
        userId,
      );

      return existingRating == null;
    } catch (e) {
      return false;
    }
  }

  // Get ratings given by a user
  Future<List<Rating>> getRatingsGivenByUser(String userId) async {
    try {
      return await _databaseHelper.getRatingsGivenByUser(userId);
    } catch (e) {
      return [];
    }
  }

  // Delete a rating (admin only)
  Future<Map<String, dynamic>> deleteRating(String ratingId) async {
    try {
      await _databaseHelper.deleteRating(ratingId);
      return {
        'success': true,
        'message': 'Rating deleted successfully',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to delete rating: ${e.toString()}',
      };
    }
  }
}
