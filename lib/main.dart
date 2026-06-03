import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:chalo_chaly/constants/app_colors.dart';
import 'package:chalo_chaly/providers/auth_provider.dart';
import 'package:chalo_chaly/providers/notification_provider.dart';
import 'package:chalo_chaly/providers/ride_provider.dart';
import 'package:chalo_chaly/providers/booking_provider.dart';
import 'package:chalo_chaly/providers/rating_provider.dart';
import 'package:chalo_chaly/providers/trip_provider.dart';
import 'package:chalo_chaly/providers/user_report_provider.dart';
// Phase 8 Providers
import 'package:chalo_chaly/providers/cancellation_provider.dart';
import 'package:chalo_chaly/providers/favorites_provider.dart';
import 'package:chalo_chaly/providers/ride_history_provider.dart';
import 'package:chalo_chaly/providers/statistics_provider.dart';
import 'package:chalo_chaly/providers/activity_log_provider.dart';
import 'package:chalo_chaly/providers/rebook_provider.dart';
import 'package:chalo_chaly/screens/splash_screen.dart';
import 'package:chalo_chaly/screens/login_screen.dart';
import 'package:chalo_chaly/screens/register_screen.dart';
import 'package:chalo_chaly/screens/driver_home_screen.dart';
import 'package:chalo_chaly/screens/passenger_home_screen.dart';
import 'package:chalo_chaly/screens/driver_dashboard_screen.dart';
import 'package:chalo_chaly/screens/passenger_dashboard_screen.dart';
import 'package:chalo_chaly/screens/profile_screen.dart';
import 'package:chalo_chaly/screens/notification_center_screen.dart';
import 'package:chalo_chaly/screens/post_ride_screen.dart';
import 'package:chalo_chaly/screens/search_rides_screen.dart';
import 'package:chalo_chaly/screens/post_travel_request_screen.dart';
import 'package:chalo_chaly/screens/search_passengers_screen.dart';
import 'package:chalo_chaly/screens/driver_requests_screen.dart';
import 'package:chalo_chaly/screens/passenger_confirmations_screen.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'dart:ui';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp();
    
    // Pass all uncaught "fatal" errors from the framework to Crashlytics
    FlutterError.onError = (errorDetails) {
      FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
    };
    
    // Pass all uncaught asynchronous errors that aren't handled by the Flutter framework to Crashlytics
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  } catch (e) {
    debugPrint('Firebase initialization failed: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Core Providers (Phase 1-4)
        ChangeNotifierProvider(
          create: (_) => AuthProvider()..init(),
        ),
        ChangeNotifierProvider(
          create: (_) => NotificationProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => RideProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => BookingProvider(),
        ),
        // Phase 6A Providers
        ChangeNotifierProvider(
          create: (_) => RatingProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => TripProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => UserReportProvider(),
        ),
        // Phase 8 Providers
        ChangeNotifierProvider(
          create: (_) => CancellationProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => FavoritesProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => RideHistoryProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => StatisticsProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => ActivityLogProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => RebookProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Chalo Chaly',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: AppColors.primaryBlue,
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.primaryBlue,
            elevation: 0,
            centerTitle: true,
            titleTextStyle: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: AppColors.veryLightGrey,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.lightGrey,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.lightGrey,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.primaryBlue,
                width: 2,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primaryBlue,
            ),
          ),
        ),
        home: const SplashScreen(),
        routes: {
          '/splash': (context) => const SplashScreen(),
          '/auth': (context) => const AuthGateway(),
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/driver-dashboard': (context) => const DriverDashboardScreen(),
          '/passenger-dashboard': (context) => const PassengerDashboardScreen(),
          '/driver-home': (context) => const DriverHomeScreen(),
          '/passenger-home': (context) => const PassengerHomeScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/notifications': (context) => const NotificationCenterScreen(),
          '/post-ride': (context) => const PostRideScreen(),
          '/search-rides': (context) => const SearchRidesScreen(),
          '/post-travel-request': (context) => const PostTravelRequestScreen(),
          '/search-passengers': (context) => const SearchPassengersScreen(),
          '/driver-requests': (context) => const DriverRequestsScreen(),
          '/passenger-confirmations': (context) => const PassengerConfirmationsScreen(),
        },
      ),
    );
  }
}

class AuthGateway extends StatelessWidget {
  const AuthGateway({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        if (authProvider.isLoggedIn) {
          if (authProvider.isDriver) {
            return const DriverDashboardScreen();
          } else {
            return const PassengerDashboardScreen();
          }
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}
