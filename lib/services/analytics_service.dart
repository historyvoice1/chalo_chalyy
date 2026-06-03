import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  // Log user registration
  Future<void> logSignUp(String method, String userType) async {
    await _analytics.logSignUp(signUpMethod: method);
    await _analytics.setUserProperty(name: 'user_type', value: userType);
  }

  // Log user login
  Future<void> logLogin(String method) async {
    await _analytics.logLogin(loginMethod: method);
  }

  // Log ride searches
  Future<void> logSearchRides(String fromCity, String toCity) async {
    await _analytics.logEvent(
      name: 'search_rides',
      parameters: {
        'from_city': fromCity,
        'to_city': toCity,
      },
    );
  }

  // Log booking requests
  Future<void> logBookingRequest({
    required String ridePostId,
    required String driverId,
    required int seats,
  }) async {
    await _analytics.logEvent(
      name: 'booking_request',
      parameters: {
        'ride_post_id': ridePostId,
        'driver_id': driverId,
        'seats': seats,
      },
    );
  }

  // Log screen views
  Future<void> logScreenView(String screenName) async {
    await _analytics.logScreenView(screenName: screenName);
  }
}
