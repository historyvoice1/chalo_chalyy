import 'package:flutter/material.dart';
import 'package:chalo_chaly/models/rating_model.dart';
import 'package:chalo_chaly/services/rating_service.dart';

class RatingProvider extends ChangeNotifier {
  final RatingService _ratingService = RatingService();

  List<Rating> _userRatings = [];
  RatingStatistics? _ratingStatistics;
  bool _isLoading = false;
  String? _errorMessage;

  List<Rating> get userRatings => _userRatings;
  RatingStatistics? get ratingStatistics => _ratingStatistics;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Create a new rating
  Future<Map<String, dynamic>> createRating({
    required String reviewerId,
    required String reviewedUserId,
    required String bookingId,
    required int rating,
    String? review,
    required String reviewerName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _ratingService.createRating(
        reviewerId: reviewerId,
        reviewedUserId: reviewedUserId,
        bookingId: bookingId,
        rating: rating,
        review: review,
        reviewerName: reviewerName,
      );

      if (result['success']) {
        // Refresh ratings
        await loadUserRatings(reviewedUserId);
        await loadRatingStatistics(reviewedUserId);
      } else {
        _errorMessage = result['message'];
      }

      _isLoading = false;
      notifyListeners();

      return result;
    } catch (e) {
      _errorMessage = 'Failed to submit rating: ${e.toString()}';
      _isLoading = false;
      notifyListeners();

      return {
        'success': false,
        'message': _errorMessage,
      };
    }
  }

  // Load user ratings
  Future<void> loadUserRatings(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _userRatings = await _ratingService.getUserRatings(userId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load ratings: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load rating statistics
  Future<void> loadRatingStatistics(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _ratingStatistics = await _ratingService.getRatingStatistics(userId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load rating statistics: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Check if user can rate a booking
  Future<bool> canRateBooking(String bookingId, String userId) async {
    try {
      return await _ratingService.canRateBooking(bookingId, userId);
    } catch (e) {
      return false;
    }
  }

  // Get rating for a specific booking
  Future<Rating?> getRatingByBooking(String bookingId, String reviewerId) async {
    try {
      return await _ratingService.getRatingByBooking(bookingId, reviewerId);
    } catch (e) {
      return null;
    }
  }

  // Clear data
  void clearData() {
    _userRatings = [];
    _ratingStatistics = null;
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }
}
