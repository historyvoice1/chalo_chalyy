import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:chalo_chaly/models/user_model.dart';
import 'package:chalo_chaly/models/notification_model.dart';
import 'package:chalo_chaly/models/user_statistics_model.dart';
import 'package:chalo_chaly/models/ride_post_model.dart';
import 'package:chalo_chaly/models/passenger_request_model.dart';
import 'package:chalo_chaly/models/city_model.dart';
import 'package:chalo_chaly/models/booking_model.dart';
import 'package:chalo_chaly/models/rating_model.dart';
import 'package:chalo_chaly/models/trip_model.dart';
import 'package:chalo_chaly/models/user_report_model.dart';
import 'package:chalo_chaly/models/favorite_user_model.dart';
import 'package:chalo_chaly/models/ride_history_model.dart';
import 'package:chalo_chaly/models/driver_statistics_model.dart';
import 'package:chalo_chaly/models/passenger_statistics_model.dart';
import 'package:chalo_chaly/models/activity_log_model.dart';
import 'package:chalo_chaly/constants/app_constants.dart';
import 'package:chalo_chaly/services/firestore_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;
  final FirestoreService _firestoreService = FirestoreService();

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  Future<void> _syncToFirestore(String table, String? id, Map<String, dynamic> data) async {
    if (id != null) {
      try {
        await _firestoreService.setDocument(table, id, data);
      } catch (e) {
        debugPrint('Firestore Sync Error: $e');
      }
    }
  }

  Future<void> _deleteFromFirestore(String table, String? id) async {
    if (id != null) {
      try {
        await _firestoreService.deleteDocument(table, id);
      } catch (e) {
        debugPrint('Firestore Sync Delete Error: $e');
      }
    }
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, AppConstants.databaseName);

    return await openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create Users table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        full_name TEXT NOT NULL,
        mobile_number TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        user_type TEXT NOT NULL,
        created_at TEXT,
        updated_at TEXT,
        is_active INTEGER DEFAULT 1,
        profile_image TEXT,
        rating REAL,
        total_rides INTEGER DEFAULT 0,
        verification_status TEXT DEFAULT 'pending',
        is_deactivated INTEGER DEFAULT 0
      )
    ''');

    // Create Notifications table
    await db.execute('''
      CREATE TABLE notifications (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        title TEXT NOT NULL,
        message TEXT NOT NULL,
        type TEXT NOT NULL,
        is_read INTEGER DEFAULT 0,
        created_at TEXT,
        related_id TEXT,
        metadata TEXT,
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    // Create User Statistics table
    await db.execute('''
      CREATE TABLE user_statistics (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL UNIQUE,
        active_posts INTEGER DEFAULT 0,
        completed_trips INTEGER DEFAULT 0,
        created_at TEXT,
        updated_at TEXT,
        average_rating REAL,
        total_earnings INTEGER,
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    // Create Cities table
    await db.execute('''
      CREATE TABLE cities (
        id TEXT PRIMARY KEY,
        city_name TEXT NOT NULL UNIQUE,
        province TEXT NOT NULL,
        latitude REAL,
        longitude REAL
      )
    ''');

    // Create Ride Posts table
    await db.execute('''
      CREATE TABLE ride_posts (
        id TEXT PRIMARY KEY,
        driver_id TEXT NOT NULL,
        from_city TEXT NOT NULL,
        to_city TEXT NOT NULL,
        travel_date TEXT NOT NULL,
        travel_day TEXT NOT NULL,
        travel_time TEXT NOT NULL,
        mobile_number TEXT NOT NULL,
        vehicle_name TEXT NOT NULL,
        vehicle_model TEXT NOT NULL,
        vehicle_number TEXT NOT NULL,
        ac_available INTEGER DEFAULT 0,
        available_seats INTEGER NOT NULL,
        fare_per_seat INTEGER NOT NULL,
        status TEXT DEFAULT 'active',
        created_at TEXT,
        expires_at TEXT,
        FOREIGN KEY (driver_id) REFERENCES users(id)
      )
    ''');

    // Create Passenger Requests table
    await db.execute('''
      CREATE TABLE passenger_requests (
        id TEXT PRIMARY KEY,
        passenger_id TEXT NOT NULL,
        from_city TEXT NOT NULL,
        to_city TEXT NOT NULL,
        travel_date TEXT NOT NULL,
        travel_day TEXT NOT NULL,
        travel_time TEXT NOT NULL,
        mobile_number TEXT NOT NULL,
        passenger_count INTEGER NOT NULL,
        status TEXT DEFAULT 'active',
        created_at TEXT,
        expires_at TEXT,
        FOREIGN KEY (passenger_id) REFERENCES users(id)
      )
    ''');

    // Create Bookings table
    await db.execute('''
      CREATE TABLE bookings (
        id TEXT PRIMARY KEY,
        driver_id TEXT NOT NULL,
        passenger_id TEXT NOT NULL,
        ride_post_id TEXT,
        passenger_request_id TEXT,
        requested_seats INTEGER NOT NULL,
        status TEXT DEFAULT 'pending',
        created_at TEXT,
        accepted_at TEXT,
        confirmed_at TEXT,
        completed_at TEXT,
        driver_name TEXT,
        passenger_name TEXT,
        driver_mobile TEXT,
        passenger_mobile TEXT,
        route TEXT,
        travel_date TEXT,
        travel_time TEXT,
        FOREIGN KEY (driver_id) REFERENCES users(id),
        FOREIGN KEY (passenger_id) REFERENCES users(id),
        FOREIGN KEY (ride_post_id) REFERENCES ride_posts(id),
        FOREIGN KEY (passenger_request_id) REFERENCES passenger_requests(id)
      )
    ''');

    // Create indexes
    await db.execute('''
      CREATE INDEX idx_mobile_number ON users(mobile_number)
    ''');

    await db.execute('''
      CREATE INDEX idx_user_type ON users(user_type)
    ''');

    await db.execute('''
      CREATE INDEX idx_notification_user ON notifications(user_id)
    ''');

    await db.execute('''
      CREATE INDEX idx_notification_read ON notifications(is_read)
    ''');

    await db.execute('''
      CREATE INDEX idx_statistics_user ON user_statistics(user_id)
    ''');

    await db.execute('''
      CREATE INDEX idx_ride_posts_driver ON ride_posts(driver_id)
    ''');

    await db.execute('''
      CREATE INDEX idx_ride_posts_route ON ride_posts(from_city, to_city)
    ''');

    await db.execute('''
      CREATE INDEX idx_ride_posts_status ON ride_posts(status)
    ''');

    await db.execute('''
      CREATE INDEX idx_passenger_requests_passenger ON passenger_requests(passenger_id)
    ''');

    await db.execute('''
      CREATE INDEX idx_passenger_requests_route ON passenger_requests(from_city, to_city)
    ''');

    await db.execute('''
      CREATE INDEX idx_passenger_requests_status ON passenger_requests(status)
    ''');

    await db.execute('''
      CREATE INDEX idx_bookings_driver ON bookings(driver_id)
    ''');

    await db.execute('''
      CREATE INDEX idx_bookings_passenger ON bookings(passenger_id)
    ''');

    await db.execute('''
      CREATE INDEX idx_bookings_ride_post ON bookings(ride_post_id)
    ''');

    await db.execute('''
      CREATE INDEX idx_bookings_passenger_request ON bookings(passenger_request_id)
    ''');

    await db.execute('''
      CREATE INDEX idx_bookings_status ON bookings(status)
    ''');

    // Insert default cities
    await _insertDefaultCities(db);
  }

  Future<void> _insertDefaultCities(Database db) async {
    final cities = [
      {'city_name': 'Peshawar', 'province': 'Khyber Pakhtunkhwa', 'latitude': 34.0151, 'longitude': 71.5249},
      {'city_name': 'Islamabad', 'province': 'Islamabad Capital Territory', 'latitude': 33.6844, 'longitude': 73.0479},
      {'city_name': 'Rawalpindi', 'province': 'Punjab', 'latitude': 33.5731, 'longitude': 73.1898},
      {'city_name': 'Lahore', 'province': 'Punjab', 'latitude': 31.5204, 'longitude': 74.3587},
      {'city_name': 'Karachi', 'province': 'Sindh', 'latitude': 24.8607, 'longitude': 67.0011},
      {'city_name': 'Faisalabad', 'province': 'Punjab', 'latitude': 31.4181, 'longitude': 72.3458},
      {'city_name': 'Multan', 'province': 'Punjab', 'latitude': 30.1575, 'longitude': 71.4454},
      {'city_name': 'Abbottabad', 'province': 'Khyber Pakhtunkhwa', 'latitude': 34.1495, 'longitude': 73.2113},
      {'city_name': 'Swat', 'province': 'Khyber Pakhtunkhwa', 'latitude': 35.2224, 'longitude': 72.4258},
      {'city_name': 'Mardan', 'province': 'Khyber Pakhtunkhwa', 'latitude': 34.1982, 'longitude': 72.0437},
      {'city_name': 'Nowshera', 'province': 'Khyber Pakhtunkhwa', 'latitude': 33.9844, 'longitude': 71.9769},
      {'city_name': 'Kohat', 'province': 'Khyber Pakhtunkhwa', 'latitude': 33.5833, 'longitude': 71.4333},
      {'city_name': 'Quetta', 'province': 'Balochistan', 'latitude': 30.1798, 'longitude': 66.9750},
      {'city_name': 'Hyderabad', 'province': 'Sindh', 'latitude': 25.3548, 'longitude': 68.3711},
      {'city_name': 'D.I. Khan', 'province': 'Khyber Pakhtunkhwa', 'latitude': 31.8453, 'longitude': 70.9289},
      {'city_name': 'Gujranwala', 'province': 'Punjab', 'latitude': 32.1814, 'longitude': 74.1855},
      {'city_name': 'Sialkot', 'province': 'Punjab', 'latitude': 32.4945, 'longitude': 74.5229},
      {'city_name': 'Sargodha', 'province': 'Punjab', 'latitude': 32.0836, 'longitude': 72.6411},
      {'city_name': 'Bahawalpur', 'province': 'Punjab', 'latitude': 29.3956, 'longitude': 71.6722},
      {'city_name': 'Sukkur', 'province': 'Sindh', 'latitude': 27.7046, 'longitude': 68.8707},
    ];

    for (var city in cities) {
      await db.insert(
        'cities',
        {
          'id': city['city_name'],
          'city_name': city['city_name'],
          'province': city['province'],
          'latitude': city['latitude'],
          'longitude': city['longitude'],
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database upgrades here
    if (oldVersion < 2) {
      // Add bookings table for Phase 4
      await db.execute('''
        CREATE TABLE IF NOT EXISTS bookings (
          id TEXT PRIMARY KEY,
          driver_id TEXT NOT NULL,
          passenger_id TEXT NOT NULL,
          ride_post_id TEXT,
          passenger_request_id TEXT,
          requested_seats INTEGER NOT NULL,
          status TEXT DEFAULT 'pending',
          created_at TEXT,
          accepted_at TEXT,
          confirmed_at TEXT,
          completed_at TEXT,
          driver_name TEXT,
          passenger_name TEXT,
          driver_mobile TEXT,
          passenger_mobile TEXT,
          route TEXT,
          travel_date TEXT,
          travel_time TEXT,
          FOREIGN KEY (driver_id) REFERENCES users(id),
          FOREIGN KEY (passenger_id) REFERENCES users(id),
          FOREIGN KEY (ride_post_id) REFERENCES ride_posts(id),
          FOREIGN KEY (passenger_request_id) REFERENCES passenger_requests(id)
        )
      ''');

      // Add booking indexes
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_bookings_driver ON bookings(driver_id)
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_bookings_passenger ON bookings(passenger_id)
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_bookings_ride_post ON bookings(ride_post_id)
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_bookings_passenger_request ON bookings(passenger_request_id)
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_bookings_status ON bookings(status)
      ''');
    }

    if (oldVersion < 3) {
      // Add ratings table for Phase 6
      await db.execute('''
        CREATE TABLE IF NOT EXISTS ratings (
          id TEXT PRIMARY KEY,
          reviewer_id TEXT NOT NULL,
          reviewed_user_id TEXT NOT NULL,
          booking_id TEXT NOT NULL,
          rating INTEGER NOT NULL CHECK(rating >= 1 AND rating <= 5),
          review TEXT,
          created_at TEXT,
          FOREIGN KEY (reviewer_id) REFERENCES users(id),
          FOREIGN KEY (reviewed_user_id) REFERENCES users(id),
          FOREIGN KEY (booking_id) REFERENCES bookings(id)
        )
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_ratings_reviewed_user ON ratings(reviewed_user_id)
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_ratings_reviewer ON ratings(reviewer_id)
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_ratings_booking ON ratings(booking_id)
      ''');

      // Add trips table for Phase 6
      await db.execute('''
        CREATE TABLE IF NOT EXISTS trips (
          id TEXT PRIMARY KEY,
          booking_id TEXT NOT NULL,
          driver_id TEXT NOT NULL,
          passenger_id TEXT NOT NULL,
          status TEXT DEFAULT 'upcoming',
          started_at TEXT,
          completed_at TEXT,
          cancelled_at TEXT,
          cancellation_reason TEXT,
          cancelled_by TEXT,
          route TEXT,
          travel_date TEXT,
          travel_time TEXT,
          FOREIGN KEY (booking_id) REFERENCES bookings(id),
          FOREIGN KEY (driver_id) REFERENCES users(id),
          FOREIGN KEY (passenger_id) REFERENCES users(id)
        )
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_trips_booking ON trips(booking_id)
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_trips_driver ON trips(driver_id)
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_trips_passenger ON trips(passenger_id)
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_trips_status ON trips(status)
      ''');

      // Add user_reports table for Phase 6
      await db.execute('''
        CREATE TABLE IF NOT EXISTS user_reports (
          id TEXT PRIMARY KEY,
          reporter_id TEXT NOT NULL,
          reported_user_id TEXT NOT NULL,
          reason TEXT NOT NULL,
          details TEXT,
          status TEXT DEFAULT 'pending',
          created_at TEXT,
          reviewed_at TEXT,
          reviewed_by TEXT,
          admin_notes TEXT,
          FOREIGN KEY (reporter_id) REFERENCES users(id),
          FOREIGN KEY (reported_user_id) REFERENCES users(id)
        )
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_reports_reporter ON user_reports(reporter_id)
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_reports_reported_user ON user_reports(reported_user_id)
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_reports_status ON user_reports(status)
      ''');
    }

    if (oldVersion < 5) {
      // Add Phase 8 tables: favorites, ride_history, driver_statistics, passenger_statistics, activity_logs
      
      // Favorites table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS favorites (
          id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          favorite_user_id TEXT NOT NULL,
          created_at TEXT,
          favorite_user_name TEXT,
          favorite_user_mobile TEXT,
          favorite_user_type TEXT,
          favorite_user_rating REAL,
          favorite_user_photo TEXT,
          FOREIGN KEY (user_id) REFERENCES users(id),
          FOREIGN KEY (favorite_user_id) REFERENCES users(id),
          UNIQUE(user_id, favorite_user_id)
        )
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_favorites_user ON favorites(user_id)
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_favorites_favorite ON favorites(favorite_user_id)
      ''');

      // Ride History table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS ride_history (
          id TEXT PRIMARY KEY,
          ride_id TEXT,
          driver_id TEXT NOT NULL,
          passenger_id TEXT NOT NULL,
          route TEXT NOT NULL,
          travel_date TEXT NOT NULL,
          travel_time TEXT NOT NULL,
          status TEXT NOT NULL,
          created_at TEXT,
          completed_at TEXT,
          driver_name TEXT,
          passenger_name TEXT,
          vehicle_name TEXT,
          vehicle_number TEXT,
          fare_amount INTEGER,
          seats_booked INTEGER,
          driver_rating REAL,
          passenger_rating REAL,
          cancellation_reason TEXT,
          cancelled_by TEXT,
          FOREIGN KEY (driver_id) REFERENCES users(id),
          FOREIGN KEY (passenger_id) REFERENCES users(id)
        )
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_ride_history_driver ON ride_history(driver_id)
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_ride_history_passenger ON ride_history(passenger_id)
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_ride_history_status ON ride_history(status)
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_ride_history_date ON ride_history(travel_date)
      ''');

      // Driver Statistics table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS driver_statistics (
          id TEXT PRIMARY KEY,
          driver_id TEXT NOT NULL UNIQUE,
          completed_trips INTEGER DEFAULT 0,
          cancelled_trips INTEGER DEFAULT 0,
          total_passengers INTEGER DEFAULT 0,
          average_rating REAL DEFAULT 0.0,
          total_earnings INTEGER DEFAULT 0,
          monthly_earnings INTEGER DEFAULT 0,
          weekly_earnings INTEGER DEFAULT 0,
          acceptance_rate REAL DEFAULT 0.0,
          response_time INTEGER DEFAULT 0,
          created_at TEXT,
          updated_at TEXT,
          FOREIGN KEY (driver_id) REFERENCES users(id)
        )
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_driver_stats_driver ON driver_statistics(driver_id)
      ''');

      // Passenger Statistics table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS passenger_statistics (
          id TEXT PRIMARY KEY,
          passenger_id TEXT NOT NULL UNIQUE,
          completed_trips INTEGER DEFAULT 0,
          cancelled_trips INTEGER DEFAULT 0,
          average_rating REAL DEFAULT 0.0,
          booking_success_rate REAL DEFAULT 0.0,
          joined_date TEXT,
          created_at TEXT,
          updated_at TEXT,
          FOREIGN KEY (passenger_id) REFERENCES users(id)
        )
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_passenger_stats_passenger ON passenger_statistics(passenger_id)
      ''');

      // Activity Logs table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS activity_logs (
          id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          action_type TEXT NOT NULL,
          action_details TEXT NOT NULL,
          created_at TEXT,
          related_id TEXT,
          metadata TEXT,
          FOREIGN KEY (user_id) REFERENCES users(id)
        )
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_activity_user ON activity_logs(user_id)
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_activity_type ON activity_logs(action_type)
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_activity_date ON activity_logs(created_at)
      ''');
    }

    if (oldVersion < 6) {
      // Phase 8 Integration & Optimization
      
      // Add missing columns to users table if they don't exist
      try {
        await db.execute('ALTER TABLE users ADD COLUMN verification_status TEXT DEFAULT "pending"');
      } catch (e) {
        debugPrint('verification_status column already exists or error: $e');
      }
      
      try {
        await db.execute('ALTER TABLE users ADD COLUMN is_deactivated INTEGER DEFAULT 0');
      } catch (e) {
        debugPrint('is_deactivated column already exists or error: $e');
      }
      
      // Add performance indexes
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_ride_history_route ON ride_history(route)
      ''');
      
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_bookings_travel_date ON bookings(travel_date)
      ''');
      
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_trips_travel_date ON trips(travel_date)
      ''');
      
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_ride_posts_travel_date ON ride_posts(travel_date)
      ''');
      
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_passenger_requests_travel_date ON passenger_requests(travel_date)
      ''');
      
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_ratings_created ON ratings(created_at)
      ''');
      
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_notifications_created ON notifications(created_at)
      ''');
      
      // Migrate user_statistics to Phase 8 tables (if user_statistics exists)
      try {
        // Check if user_statistics table exists
        final tables = await db.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='table' AND name='user_statistics'"
        );
        
        if (tables.isNotEmpty) {
          // Migrate driver statistics
          await db.execute('''
            INSERT OR IGNORE INTO driver_statistics 
            (id, driver_id, completed_trips, average_rating, created_at, updated_at)
            SELECT 
              us.user_id || '_stats',
              us.user_id,
              COALESCE(us.completed_trips, 0),
              COALESCE(us.average_rating, 0.0),
              datetime('now'),
              datetime('now')
            FROM user_statistics us
            WHERE EXISTS (
              SELECT 1 FROM users u 
              WHERE u.id = us.user_id AND u.user_type = 'driver'
            )
          ''');
          
          // Migrate passenger statistics
          await db.execute('''
            INSERT OR IGNORE INTO passenger_statistics 
            (id, passenger_id, completed_trips, average_rating, joined_date, created_at, updated_at)
            SELECT 
              us.user_id || '_stats',
              us.user_id,
              COALESCE(us.completed_trips, 0),
              COALESCE(us.average_rating, 0.0),
              (SELECT created_at FROM users WHERE id = us.user_id),
              datetime('now'),
              datetime('now')
            FROM user_statistics us
            WHERE EXISTS (
              SELECT 1 FROM users u 
              WHERE u.id = us.user_id AND u.user_type = 'passenger'
            )
          ''');
        }
      } catch (e) {
        // user_statistics table doesn't exist, skip migration
        debugPrint('Statistics migration skipped: $e');
      }
    }
    
    if (oldVersion < 7) {
      // Fix missing columns in users table
      try {
        await db.execute('ALTER TABLE users ADD COLUMN verification_status TEXT DEFAULT "pending"');
      } catch (e) {
        debugPrint('verification_status column already exists or error: $e');
      }
      
      try {
        await db.execute('ALTER TABLE users ADD COLUMN is_deactivated INTEGER DEFAULT 0');
      } catch (e) {
        debugPrint('is_deactivated column already exists or error: $e');
      }
    }
  }

  // User Operations
  Future<String> insertUser(User user) async {
    final db = await database;
    try {
      await db.insert(
        'users',
        user.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await _syncToFirestore('users', user.id, user.toJson());
      return user.id ?? '';
    } catch (e) {
      throw Exception('Error inserting user: $e');
    }
  }

  Future<User?> getUserById(String id) async {
    final db = await database;
    try {
      final result = await db.query(
        'users',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (result.isNotEmpty) {
        return User.fromJson(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching user: $e');
    }
  }

  Future<User?> getUserByMobileNumber(String mobileNumber) async {
    final db = await database;
    try {
      final result = await db.query(
        'users',
        where: 'mobile_number = ?',
        whereArgs: [mobileNumber],
      );

      if (result.isNotEmpty) {
        return User.fromJson(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching user by mobile: $e');
    }
  }

  Future<bool> mobileNumberExists(String mobileNumber) async {
    final db = await database;
    try {
      final result = await db.query(
        'users',
        where: 'mobile_number = ?',
        whereArgs: [mobileNumber],
      );
      return result.isNotEmpty;
    } catch (e) {
      throw Exception('Error checking mobile number: $e');
    }
  }

  Future<int> updateUser(User user) async {
    final db = await database;
    try {
      final updatedUser = user.copyWith(updatedAt: DateTime.now());
      final result = await db.update(
        'users',
        updatedUser.toJson(),
        where: 'id = ?',
        whereArgs: [user.id],
      );
      await _syncToFirestore('users', user.id, updatedUser.toJson());
      return result;
    } catch (e) {
      throw Exception('Error updating user: $e');
    }
  }

  Future<int> deleteUser(String id) async {
    final db = await database;
    try {
      final result = await db.delete(
        'users',
        where: 'id = ?',
        whereArgs: [id],
      );
      await _deleteFromFirestore('users', id);
      return result;
    } catch (e) {
      throw Exception('Error deleting user: $e');
    }
  }

  Future<List<User>> getAllUsers() async {
    final db = await database;
    try {
      final result = await db.query('users');
      return result.map((json) => User.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching all users: $e');
    }
  }

  Future<List<User>> getUsersByType(String userType) async {
    final db = await database;
    try {
      final result = await db.query(
        'users',
        where: 'user_type = ?',
        whereArgs: [userType],
      );
      return result.map((json) => User.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching users by type: $e');
    }
  }

  Future<void> clearAllUsers() async {
    final db = await database;
    try {
      await db.delete('users');
    } catch (e) {
      throw Exception('Error clearing users: $e');
    }
  }

  Future<void> closeDatabase() async {
    final db = await database;
    await db.close();
  }

  // Notification Operations
  Future<String> insertNotification(NotificationModel notification) async {
    final db = await database;
    try {
      await db.insert(
        'notifications',
        notification.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await _syncToFirestore('notifications', notification.id, notification.toJson());
      return notification.id ?? '';
    } catch (e) {
      throw Exception('Error inserting notification: $e');
    }
  }

  Future<List<NotificationModel>> getNotificationsByUserId(String userId) async {
    final db = await database;
    try {
      try {
        final querySnapshot = await FirebaseFirestore.instance
            .collection('notifications')
            .where('user_id', isEqualTo: userId)
            .get();
        for (var doc in querySnapshot.docs) {
          final notification = NotificationModel.fromJson(doc.data());
          await db.insert(
            'notifications',
            notification.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      } catch (e) {
        debugPrint('Firestore getNotificationsByUserId error: $e');
      }

      final result = await db.query(
        'notifications',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'created_at DESC',
      );
      return result.map((json) => NotificationModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching notifications: $e');
    }
  }

  Future<List<NotificationModel>> getUnreadNotifications(String userId) async {
    final db = await database;
    try {
      final result = await db.query(
        'notifications',
        where: 'user_id = ? AND is_read = 0',
        whereArgs: [userId],
        orderBy: 'created_at DESC',
      );
      return result.map((json) => NotificationModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching unread notifications: $e');
    }
  }

  Future<int> markNotificationAsRead(String notificationId) async {
    final db = await database;
    try {
      return await db.update(
        'notifications',
        {'is_read': 1},
        where: 'id = ?',
        whereArgs: [notificationId],
      );
    } catch (e) {
      throw Exception('Error marking notification as read: $e');
    }
  }

  Future<int> markAllNotificationsAsRead(String userId) async {
    final db = await database;
    try {
      return await db.update(
        'notifications',
        {'is_read': 1},
        where: 'user_id = ?',
        whereArgs: [userId],
      );
    } catch (e) {
      throw Exception('Error marking all notifications as read: $e');
    }
  }

  Future<int> deleteNotification(String notificationId) async {
    final db = await database;
    try {
      return await db.delete(
        'notifications',
        where: 'id = ?',
        whereArgs: [notificationId],
      );
    } catch (e) {
      throw Exception('Error deleting notification: $e');
    }
  }

  // User Statistics Operations
  Future<String> insertUserStatistics(UserStatistics statistics) async {
    final db = await database;
    try {
      await db.insert(
        'user_statistics',
        statistics.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return statistics.id ?? '';
    } catch (e) {
      throw Exception('Error inserting user statistics: $e');
    }
  }

  Future<UserStatistics?> getUserStatistics(String userId) async {
    final db = await database;
    try {
      final result = await db.query(
        'user_statistics',
        where: 'user_id = ?',
        whereArgs: [userId],
      );

      if (result.isNotEmpty) {
        return UserStatistics.fromJson(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching user statistics: $e');
    }
  }

  Future<int> updateUserStatistics(UserStatistics statistics) async {
    final db = await database;
    try {
      return await db.update(
        'user_statistics',
        statistics.copyWith(updatedAt: DateTime.now()).toJson(),
        where: 'user_id = ?',
        whereArgs: [statistics.userId],
      );
    } catch (e) {
      throw Exception('Error updating user statistics: $e');
    }
  }

  Future<int> incrementActivePosts(String userId) async {
    try {
      final stats = await getUserStatistics(userId);
      if (stats != null) {
        return await updateUserStatistics(
          stats.copyWith(activePosts: stats.activePosts + 1),
        );
      }
      return 0;
    } catch (e) {
      throw Exception('Error incrementing active posts: $e');
    }
  }

  Future<int> incrementCompletedTrips(String userId) async {
    try {
      final stats = await getUserStatistics(userId);
      if (stats != null) {
        return await updateUserStatistics(
          stats.copyWith(completedTrips: stats.completedTrips + 1),
        );
      }
      return 0;
    } catch (e) {
      throw Exception('Error incrementing completed trips: $e');
    }
  }

  // Ride Posts Operations
  Future<String> insertRidePost(RidePost ridePost) async {
    final db = await database;
    try {
      await db.insert(
        'ride_posts',
        ridePost.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await _syncToFirestore('ride_posts', ridePost.id, ridePost.toJson());
      return ridePost.id ?? '';
    } catch (e) {
      throw Exception('Error inserting ride post: $e');
    }
  }

  Future<RidePost?> getRidePostById(String id) async {
    final db = await database;
    try {
      final result = await db.query(
        'ride_posts',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (result.isNotEmpty) {
        return RidePost.fromJson(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching ride post: $e');
    }
  }

  Future<List<RidePost>> getRidePostsByDriver(String driverId) async {
    final db = await database;
    try {
      final result = await db.query(
        'ride_posts',
        where: 'driver_id = ?',
        whereArgs: [driverId],
        orderBy: 'created_at DESC',
      );
      return result.map((json) => RidePost.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching driver ride posts: $e');
    }
  }

  Future<List<RidePost>> searchRidesByRoute(String fromCity, String toCity) async {
    final db = await database;
    try {
      // 1. Fetch from Firestore and cache in SQLite
      try {
        final querySnapshot = await FirebaseFirestore.instance
            .collection('ride_posts')
            .where('from_city', isEqualTo: fromCity)
            .where('to_city', isEqualTo: toCity)
            .where('status', isEqualTo: 'active')
            .get();
        for (var doc in querySnapshot.docs) {
          final ride = RidePost.fromJson(doc.data());
          await db.insert(
            'ride_posts',
            ride.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      } catch (e) {
        debugPrint('Firestore search fetch error: $e');
      }

      // 2. Query SQLite
      final result = await db.query(
        'ride_posts',
        where: 'from_city = ? AND to_city = ? AND status = ?',
        whereArgs: [fromCity, toCity, 'active'],
        orderBy: 'travel_date ASC, travel_time ASC',
      );
      return result.map((json) => RidePost.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error searching rides: $e');
    }
  }

  Future<int> updateRidePost(RidePost ridePost) async {
    final db = await database;
    try {
      final result = await db.update(
        'ride_posts',
        ridePost.toJson(),
        where: 'id = ?',
        whereArgs: [ridePost.id],
      );
      await _syncToFirestore('ride_posts', ridePost.id, ridePost.toJson());
      return result;
    } catch (e) {
      throw Exception('Error updating ride post: $e');
    }
  }

  Future<int> deleteRidePost(String id) async {
    final db = await database;
    try {
      final result = await db.delete(
        'ride_posts',
        where: 'id = ?',
        whereArgs: [id],
      );
      await _deleteFromFirestore('ride_posts', id);
      return result;
    } catch (e) {
      throw Exception('Error deleting ride post: $e');
    }
  }

  Future<int> expireRidePosts() async {
    final db = await database;
    try {
      return await db.update(
        'ride_posts',
        {'status': 'expired'},
        where: 'expires_at < ? AND status = ?',
        whereArgs: [DateTime.now().toIso8601String(), 'active'],
      );
    } catch (e) {
      throw Exception('Error expiring ride posts: $e');
    }
  }

  // Passenger Requests Operations
  Future<String> insertPassengerRequest(PassengerRequest request) async {
    final db = await database;
    try {
      await db.insert(
        'passenger_requests',
        request.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await _syncToFirestore('passenger_requests', request.id, request.toJson());
      return request.id ?? '';
    } catch (e) {
      throw Exception('Error inserting passenger request: $e');
    }
  }

  Future<PassengerRequest?> getPassengerRequestById(String id) async {
    final db = await database;
    try {
      final result = await db.query(
        'passenger_requests',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (result.isNotEmpty) {
        return PassengerRequest.fromJson(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching passenger request: $e');
    }
  }

  Future<List<PassengerRequest>> getPassengerRequestsByPassenger(String passengerId) async {
    final db = await database;
    try {
      final result = await db.query(
        'passenger_requests',
        where: 'passenger_id = ?',
        whereArgs: [passengerId],
        orderBy: 'created_at DESC',
      );
      return result.map((json) => PassengerRequest.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching passenger requests: $e');
    }
  }

  Future<List<PassengerRequest>> searchPassengerRequestsByRoute(String fromCity, String toCity) async {
    final db = await database;
    try {
      // 1. Fetch from Firestore and cache in SQLite
      try {
        final querySnapshot = await FirebaseFirestore.instance
            .collection('passenger_requests')
            .where('from_city', isEqualTo: fromCity)
            .where('to_city', isEqualTo: toCity)
            .where('status', isEqualTo: 'active')
            .get();
        for (var doc in querySnapshot.docs) {
          final request = PassengerRequest.fromJson(doc.data());
          await db.insert(
            'passenger_requests',
            request.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      } catch (e) {
        debugPrint('Firestore search passenger requests fetch error: $e');
      }

      // 2. Query SQLite
      final result = await db.query(
        'passenger_requests',
        where: 'from_city = ? AND to_city = ? AND status = ?',
        whereArgs: [fromCity, toCity, 'active'],
        orderBy: 'travel_date ASC, travel_time ASC',
      );
      return result.map((json) => PassengerRequest.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error searching passenger requests: $e');
    }
  }

  Future<int> updatePassengerRequest(PassengerRequest request) async {
    final db = await database;
    try {
      final result = await db.update(
        'passenger_requests',
        request.toJson(),
        where: 'id = ?',
        whereArgs: [request.id],
      );
      await _syncToFirestore('passenger_requests', request.id, request.toJson());
      return result;
    } catch (e) {
      throw Exception('Error updating passenger request: $e');
    }
  }

  Future<int> deletePassengerRequest(String id) async {
    final db = await database;
    try {
      final result = await db.delete(
        'passenger_requests',
        where: 'id = ?',
        whereArgs: [id],
      );
      await _deleteFromFirestore('passenger_requests', id);
      return result;
    } catch (e) {
      throw Exception('Error deleting passenger request: $e');
    }
  }

  Future<int> expirePassengerRequests() async {
    final db = await database;
    try {
      return await db.update(
        'passenger_requests',
        {'status': 'expired'},
        where: 'expires_at < ? AND status = ?',
        whereArgs: [DateTime.now().toIso8601String(), 'active'],
      );
    } catch (e) {
      throw Exception('Error expiring passenger requests: $e');
    }
  }

  // Cities Operations
  Future<List<City>> getAllCities() async {
    final db = await database;
    try {
      final result = await db.query(
        'cities',
        orderBy: 'city_name ASC',
      );
      return result.map((json) => City.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching cities: $e');
    }
  }

  Future<List<City>> searchCities(String query) async {
    final db = await database;
    try {
      final result = await db.query(
        'cities',
        where: 'city_name LIKE ?',
        whereArgs: ['%$query%'],
        orderBy: 'city_name ASC',
      );
      return result.map((json) => City.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error searching cities: $e');
    }
  }

  Future<City?> getCityByName(String cityName) async {
    final db = await database;
    try {
      final result = await db.query(
        'cities',
        where: 'city_name = ?',
        whereArgs: [cityName],
      );

      if (result.isNotEmpty) {
        return City.fromJson(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching city: $e');
    }
  }

  // Booking Operations
  Future<String> insertBooking(Booking booking) async {
    final db = await database;
    try {
      await db.insert(
        'bookings',
        booking.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await _syncToFirestore('bookings', booking.id, booking.toJson());
      return booking.id ?? '';
    } catch (e) {
      throw Exception('Error inserting booking: $e');
    }
  }

  Future<Booking?> getBookingById(String id) async {
    final db = await database;
    try {
      // Try to fetch from Firestore to get real-time state first
      try {
        final doc = await FirebaseFirestore.instance.collection('bookings').doc(id).get();
        if (doc.exists && doc.data() != null) {
          final booking = Booking.fromJson(doc.data()!);
          await db.insert(
            'bookings',
            booking.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      } catch (e) {
        debugPrint('Firestore getBookingById error: $e');
      }

      final result = await db.query(
        'bookings',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (result.isNotEmpty) {
        return Booking.fromJson(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching booking: $e');
    }
  }

  Future<List<Booking>> getBookingsByDriver(String driverId) async {
    final db = await database;
    try {
      try {
        final querySnapshot = await FirebaseFirestore.instance
            .collection('bookings')
            .where('driver_id', isEqualTo: driverId)
            .get();
        for (var doc in querySnapshot.docs) {
          final booking = Booking.fromJson(doc.data());
          await db.insert(
            'bookings',
            booking.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      } catch (e) {
        debugPrint('Firestore getBookingsByDriver fetch error: $e');
      }

      final result = await db.query(
        'bookings',
        where: 'driver_id = ?',
        whereArgs: [driverId],
        orderBy: 'created_at DESC',
      );
      return result.map((json) => Booking.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching driver bookings: $e');
    }
  }

  Future<List<Booking>> getBookingsByPassenger(String passengerId) async {
    final db = await database;
    try {
      try {
        final querySnapshot = await FirebaseFirestore.instance
            .collection('bookings')
            .where('passenger_id', isEqualTo: passengerId)
            .get();
        for (var doc in querySnapshot.docs) {
          final booking = Booking.fromJson(doc.data());
          await db.insert(
            'bookings',
            booking.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      } catch (e) {
        debugPrint('Firestore getBookingsByPassenger fetch error: $e');
      }

      final result = await db.query(
        'bookings',
        where: 'passenger_id = ?',
        whereArgs: [passengerId],
        orderBy: 'created_at DESC',
      );
      return result.map((json) => Booking.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching passenger bookings: $e');
    }
  }

  Future<List<Booking>> getPendingBookingsByDriver(String driverId) async {
    final db = await database;
    try {
      final result = await db.query(
        'bookings',
        where: 'driver_id = ? AND status = ?',
        whereArgs: [driverId, 'pending'],
        orderBy: 'created_at DESC',
      );
      return result.map((json) => Booking.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching pending driver bookings: $e');
    }
  }

  Future<List<Booking>> getAcceptedBookingsByPassenger(String passengerId) async {
    final db = await database;
    try {
      final result = await db.query(
        'bookings',
        where: 'passenger_id = ? AND status = ?',
        whereArgs: [passengerId, 'accepted'],
        orderBy: 'created_at DESC',
      );
      return result.map((json) => Booking.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching accepted passenger bookings: $e');
    }
  }

  Future<List<Booking>> getConfirmedBookingsByDriver(String driverId) async {
    final db = await database;
    try {
      final result = await db.query(
        'bookings',
        where: 'driver_id = ? AND status = ?',
        whereArgs: [driverId, 'confirmed'],
        orderBy: 'confirmed_at DESC',
      );
      return result.map((json) => Booking.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching confirmed driver bookings: $e');
    }
  }

  Future<List<Booking>> getConfirmedBookingsByPassenger(String passengerId) async {
    final db = await database;
    try {
      final result = await db.query(
        'bookings',
        where: 'passenger_id = ? AND status = ?',
        whereArgs: [passengerId, 'confirmed'],
        orderBy: 'confirmed_at DESC',
      );
      return result.map((json) => Booking.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching confirmed passenger bookings: $e');
    }
  }

  Future<List<Booking>> getConfirmedBookingsByRide(String ridePostId) async {
    final db = await database;
    try {
      final result = await db.query(
        'bookings',
        where: 'ride_post_id = ? AND status = ?',
        whereArgs: [ridePostId, 'confirmed'],
        orderBy: 'confirmed_at DESC',
      );
      return result.map((json) => Booking.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching confirmed ride bookings: $e');
    }
  }

  Future<Booking?> getBookingByRideAndPassenger(String ridePostId, String passengerId) async {
    final db = await database;
    try {
      final result = await db.query(
        'bookings',
        where: 'ride_post_id = ? AND passenger_id = ?',
        whereArgs: [ridePostId, passengerId],
        orderBy: 'created_at DESC',
        limit: 1,
      );

      if (result.isNotEmpty) {
        return Booking.fromJson(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching booking by ride and passenger: $e');
    }
  }

  Future<Booking?> getBookingByRequestAndDriver(String passengerRequestId, String driverId) async {
    final db = await database;
    try {
      final result = await db.query(
        'bookings',
        where: 'passenger_request_id = ? AND driver_id = ?',
        whereArgs: [passengerRequestId, driverId],
        orderBy: 'created_at DESC',
        limit: 1,
      );

      if (result.isNotEmpty) {
        return Booking.fromJson(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching booking by request and driver: $e');
    }
  }

  Future<int> updateBooking(Booking booking) async {
    final db = await database;
    try {
      final result = await db.update(
        'bookings',
        booking.toJson(),
        where: 'id = ?',
        whereArgs: [booking.id],
      );
      await _syncToFirestore('bookings', booking.id, booking.toJson());
      return result;
    } catch (e) {
      throw Exception('Error updating booking: $e');
    }
  }

  Future<int> deleteBooking(String id) async {
    final db = await database;
    try {
      final result = await db.delete(
        'bookings',
        where: 'id = ?',
        whereArgs: [id],
      );
      await _deleteFromFirestore('bookings', id);
      return result;
    } catch (e) {
      throw Exception('Error deleting booking: $e');
    }
  }

  // Rating Operations
  Future<String> insertRating(Rating rating) async {
    final db = await database;
    try {
      await db.insert(
        'ratings',
        rating.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return rating.id ?? '';
    } catch (e) {
      throw Exception('Error inserting rating: $e');
    }
  }

  Future<Rating?> getRatingById(String id) async {
    final db = await database;
    try {
      final result = await db.query(
        'ratings',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (result.isNotEmpty) {
        return Rating.fromJson(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching rating: $e');
    }
  }

  Future<List<Rating>> getRatingsByUser(String userId) async {
    final db = await database;
    try {
      final result = await db.query(
        'ratings',
        where: 'reviewed_user_id = ?',
        whereArgs: [userId],
        orderBy: 'created_at DESC',
      );
      return result.map((json) => Rating.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching user ratings: $e');
    }
  }

  Future<List<Rating>> getRatingsGivenByUser(String userId) async {
    final db = await database;
    try {
      final result = await db.query(
        'ratings',
        where: 'reviewer_id = ?',
        whereArgs: [userId],
        orderBy: 'created_at DESC',
      );
      return result.map((json) => Rating.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching ratings given by user: $e');
    }
  }

  Future<Rating?> getRatingByBooking(String bookingId, String reviewerId) async {
    final db = await database;
    try {
      final result = await db.query(
        'ratings',
        where: 'booking_id = ? AND reviewer_id = ?',
        whereArgs: [bookingId, reviewerId],
        limit: 1,
      );

      if (result.isNotEmpty) {
        return Rating.fromJson(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching rating by booking: $e');
    }
  }

  Future<int> deleteRating(String id) async {
    final db = await database;
    try {
      return await db.delete(
        'ratings',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw Exception('Error deleting rating: $e');
    }
  }

  // Trip Operations
  Future<String> insertTrip(Trip trip) async {
    final db = await database;
    try {
      await db.insert(
        'trips',
        trip.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return trip.id ?? '';
    } catch (e) {
      throw Exception('Error inserting trip: $e');
    }
  }

  Future<Trip?> getTripById(String id) async {
    final db = await database;
    try {
      final result = await db.query(
        'trips',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (result.isNotEmpty) {
        return Trip.fromJson(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching trip: $e');
    }
  }

  Future<Trip?> getTripByBooking(String bookingId) async {
    final db = await database;
    try {
      final result = await db.query(
        'trips',
        where: 'booking_id = ?',
        whereArgs: [bookingId],
        limit: 1,
      );

      if (result.isNotEmpty) {
        return Trip.fromJson(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching trip by booking: $e');
    }
  }

  Future<List<Trip>> getTripsByDriver(String driverId) async {
    final db = await database;
    try {
      final result = await db.query(
        'trips',
        where: 'driver_id = ?',
        whereArgs: [driverId],
        orderBy: 'created_at DESC',
      );
      return result.map((json) => Trip.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching driver trips: $e');
    }
  }

  Future<List<Trip>> getTripsByPassenger(String passengerId) async {
    final db = await database;
    try {
      final result = await db.query(
        'trips',
        where: 'passenger_id = ?',
        whereArgs: [passengerId],
        orderBy: 'created_at DESC',
      );
      return result.map((json) => Trip.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching passenger trips: $e');
    }
  }

  Future<List<Trip>> getUpcomingTripsByDriver(String driverId) async {
    final db = await database;
    try {
      final result = await db.query(
        'trips',
        where: 'driver_id = ? AND status = ?',
        whereArgs: [driverId, 'upcoming'],
        orderBy: 'travel_date ASC',
      );
      return result.map((json) => Trip.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching upcoming driver trips: $e');
    }
  }

  Future<List<Trip>> getUpcomingTripsByPassenger(String passengerId) async {
    final db = await database;
    try {
      final result = await db.query(
        'trips',
        where: 'passenger_id = ? AND status = ?',
        whereArgs: [passengerId, 'upcoming'],
        orderBy: 'travel_date ASC',
      );
      return result.map((json) => Trip.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching upcoming passenger trips: $e');
    }
  }

  Future<List<Trip>> getInProgressTripsByDriver(String driverId) async {
    final db = await database;
    try {
      final result = await db.query(
        'trips',
        where: 'driver_id = ? AND status = ?',
        whereArgs: [driverId, 'in_progress'],
        orderBy: 'started_at DESC',
      );
      return result.map((json) => Trip.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching in-progress driver trips: $e');
    }
  }

  Future<List<Trip>> getInProgressTripsByPassenger(String passengerId) async {
    final db = await database;
    try {
      final result = await db.query(
        'trips',
        where: 'passenger_id = ? AND status = ?',
        whereArgs: [passengerId, 'in_progress'],
        orderBy: 'started_at DESC',
      );
      return result.map((json) => Trip.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching in-progress passenger trips: $e');
    }
  }

  Future<List<Trip>> getCompletedTripsByDriver(String driverId) async {
    final db = await database;
    try {
      final result = await db.query(
        'trips',
        where: 'driver_id = ? AND status = ?',
        whereArgs: [driverId, 'completed'],
        orderBy: 'completed_at DESC',
      );
      return result.map((json) => Trip.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching completed driver trips: $e');
    }
  }

  Future<List<Trip>> getCompletedTripsByPassenger(String passengerId) async {
    final db = await database;
    try {
      final result = await db.query(
        'trips',
        where: 'passenger_id = ? AND status = ?',
        whereArgs: [passengerId, 'completed'],
        orderBy: 'completed_at DESC',
      );
      return result.map((json) => Trip.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching completed passenger trips: $e');
    }
  }

  Future<List<Trip>> getCancelledTripsByDriver(String driverId) async {
    final db = await database;
    try {
      final result = await db.query(
        'trips',
        where: 'driver_id = ? AND status = ?',
        whereArgs: [driverId, 'cancelled'],
        orderBy: 'cancelled_at DESC',
      );
      return result.map((json) => Trip.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching cancelled driver trips: $e');
    }
  }

  Future<List<Trip>> getCancelledTripsByPassenger(String passengerId) async {
    final db = await database;
    try {
      final result = await db.query(
        'trips',
        where: 'passenger_id = ? AND status = ?',
        whereArgs: [passengerId, 'cancelled'],
        orderBy: 'cancelled_at DESC',
      );
      return result.map((json) => Trip.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching cancelled passenger trips: $e');
    }
  }

  Future<int> updateTrip(Trip trip) async {
    final db = await database;
    try {
      return await db.update(
        'trips',
        trip.toJson(),
        where: 'id = ?',
        whereArgs: [trip.id],
      );
    } catch (e) {
      throw Exception('Error updating trip: $e');
    }
  }

  Future<int> deleteTrip(String id) async {
    final db = await database;
    try {
      return await db.delete(
        'trips',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw Exception('Error deleting trip: $e');
    }
  }

  // User Report Operations
  Future<String> insertUserReport(UserReport report) async {
    final db = await database;
    try {
      await db.insert(
        'user_reports',
        report.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return report.id ?? '';
    } catch (e) {
      throw Exception('Error inserting user report: $e');
    }
  }

  Future<UserReport?> getUserReportById(String id) async {
    final db = await database;
    try {
      final result = await db.query(
        'user_reports',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (result.isNotEmpty) {
        return UserReport.fromJson(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching user report: $e');
    }
  }

  Future<List<UserReport>> getReportsByReporter(String reporterId) async {
    final db = await database;
    try {
      final result = await db.query(
        'user_reports',
        where: 'reporter_id = ?',
        whereArgs: [reporterId],
        orderBy: 'created_at DESC',
      );
      return result.map((json) => UserReport.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching reports by reporter: $e');
    }
  }

  Future<List<UserReport>> getReportsByReportedUser(String reportedUserId) async {
    final db = await database;
    try {
      final result = await db.query(
        'user_reports',
        where: 'reported_user_id = ?',
        whereArgs: [reportedUserId],
        orderBy: 'created_at DESC',
      );
      return result.map((json) => UserReport.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching reports by reported user: $e');
    }
  }

  Future<List<UserReport>> getPendingReports() async {
    final db = await database;
    try {
      final result = await db.query(
        'user_reports',
        where: 'status = ?',
        whereArgs: ['pending'],
        orderBy: 'created_at DESC',
      );
      return result.map((json) => UserReport.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching pending reports: $e');
    }
  }

  Future<List<UserReport>> getAllReports() async {
    final db = await database;
    try {
      final result = await db.query(
        'user_reports',
        orderBy: 'created_at DESC',
      );
      return result.map((json) => UserReport.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching all reports: $e');
    }
  }

  Future<int> updateUserReport(UserReport report) async {
    final db = await database;
    try {
      return await db.update(
        'user_reports',
        report.toJson(),
        where: 'id = ?',
        whereArgs: [report.id],
      );
    } catch (e) {
      throw Exception('Error updating user report: $e');
    }
  }

  Future<int> deleteUserReport(String id) async {
    final db = await database;
    try {
      return await db.delete(
        'user_reports',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw Exception('Error deleting user report: $e');
    }
  }

  // ========== PHASE 8: FAVORITES OPERATIONS ==========
  
  Future<String> insertFavorite(FavoriteUser favorite) async {
    final db = await database;
    try {
      await db.insert(
        'favorites',
        favorite.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return favorite.id ?? '';
    } catch (e) {
      throw Exception('Error inserting favorite: $e');
    }
  }

  Future<List<FavoriteUser>> getFavoritesByUser(String userId) async {
    final db = await database;
    try {
      final result = await db.query(
        'favorites',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'created_at DESC',
      );
      return result.map((json) => FavoriteUser.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching favorites: $e');
    }
  }

  Future<FavoriteUser?> getFavorite(String userId, String favoriteUserId) async {
    final db = await database;
    try {
      final result = await db.query(
        'favorites',
        where: 'user_id = ? AND favorite_user_id = ?',
        whereArgs: [userId, favoriteUserId],
        limit: 1,
      );

      if (result.isNotEmpty) {
        return FavoriteUser.fromJson(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching favorite: $e');
    }
  }

  Future<bool> isFavorite(String userId, String favoriteUserId) async {
    final db = await database;
    try {
      final result = await db.query(
        'favorites',
        where: 'user_id = ? AND favorite_user_id = ?',
        whereArgs: [userId, favoriteUserId],
        limit: 1,
      );
      return result.isNotEmpty;
    } catch (e) {
      throw Exception('Error checking favorite: $e');
    }
  }

  Future<int> deleteFavorite(String userId, String favoriteUserId) async {
    final db = await database;
    try {
      return await db.delete(
        'favorites',
        where: 'user_id = ? AND favorite_user_id = ?',
        whereArgs: [userId, favoriteUserId],
      );
    } catch (e) {
      throw Exception('Error deleting favorite: $e');
    }
  }

  Future<List<FavoriteUser>> getUsersWhoFavorited(String userId) async {
    final db = await database;
    try {
      final result = await db.query(
        'favorites',
        where: 'favorite_user_id = ?',
        whereArgs: [userId],
        orderBy: 'created_at DESC',
      );
      return result.map((json) => FavoriteUser.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching users who favorited: $e');
    }
  }

  // ========== PHASE 8: RIDE HISTORY OPERATIONS ==========
  
  Future<String> insertRideHistory(RideHistory history) async {
    final db = await database;
    try {
      await db.insert(
        'ride_history',
        history.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return history.id ?? '';
    } catch (e) {
      throw Exception('Error inserting ride history: $e');
    }
  }

  Future<RideHistory?> getRideHistoryById(String id) async {
    final db = await database;
    try {
      final result = await db.query(
        'ride_history',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (result.isNotEmpty) {
        return RideHistory.fromJson(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching ride history: $e');
    }
  }

  Future<List<RideHistory>> getRideHistoryByDriver(String driverId) async {
    final db = await database;
    try {
      final result = await db.query(
        'ride_history',
        where: 'driver_id = ?',
        whereArgs: [driverId],
        orderBy: 'completed_at DESC, created_at DESC',
      );
      return result.map((json) => RideHistory.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching driver ride history: $e');
    }
  }

  Future<List<RideHistory>> getRideHistoryByPassenger(String passengerId) async {
    final db = await database;
    try {
      final result = await db.query(
        'ride_history',
        where: 'passenger_id = ?',
        whereArgs: [passengerId],
        orderBy: 'completed_at DESC, created_at DESC',
      );
      return result.map((json) => RideHistory.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching passenger ride history: $e');
    }
  }

  Future<int> updateRideHistory(RideHistory history) async {
    final db = await database;
    try {
      return await db.update(
        'ride_history',
        history.toJson(),
        where: 'id = ?',
        whereArgs: [history.id],
      );
    } catch (e) {
      throw Exception('Error updating ride history: $e');
    }
  }

  Future<int> deleteRideHistory(String id) async {
    final db = await database;
    try {
      return await db.delete(
        'ride_history',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw Exception('Error deleting ride history: $e');
    }
  }

  // ========== PHASE 8: DRIVER STATISTICS OPERATIONS ==========
  
  Future<String> insertDriverStatistics(DriverStatistics statistics) async {
    final db = await database;
    try {
      await db.insert(
        'driver_statistics',
        statistics.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return statistics.id ?? '';
    } catch (e) {
      throw Exception('Error inserting driver statistics: $e');
    }
  }

  Future<DriverStatistics?> getDriverStatistics(String driverId) async {
    final db = await database;
    try {
      final result = await db.query(
        'driver_statistics',
        where: 'driver_id = ?',
        whereArgs: [driverId],
        limit: 1,
      );

      if (result.isNotEmpty) {
        return DriverStatistics.fromJson(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching driver statistics: $e');
    }
  }

  Future<int> updateDriverStatistics(DriverStatistics statistics) async {
    final db = await database;
    try {
      return await db.update(
        'driver_statistics',
        statistics.toJson(),
        where: 'driver_id = ?',
        whereArgs: [statistics.driverId],
      );
    } catch (e) {
      throw Exception('Error updating driver statistics: $e');
    }
  }

  Future<int> deleteDriverStatistics(String driverId) async {
    final db = await database;
    try {
      return await db.delete(
        'driver_statistics',
        where: 'driver_id = ?',
        whereArgs: [driverId],
      );
    } catch (e) {
      throw Exception('Error deleting driver statistics: $e');
    }
  }

  // ========== PHASE 8: PASSENGER STATISTICS OPERATIONS ==========
  
  Future<String> insertPassengerStatistics(PassengerStatistics statistics) async {
    final db = await database;
    try {
      await db.insert(
        'passenger_statistics',
        statistics.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return statistics.id ?? '';
    } catch (e) {
      throw Exception('Error inserting passenger statistics: $e');
    }
  }

  Future<PassengerStatistics?> getPassengerStatistics(String passengerId) async {
    final db = await database;
    try {
      final result = await db.query(
        'passenger_statistics',
        where: 'passenger_id = ?',
        whereArgs: [passengerId],
        limit: 1,
      );

      if (result.isNotEmpty) {
        return PassengerStatistics.fromJson(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching passenger statistics: $e');
    }
  }

  Future<int> updatePassengerStatistics(PassengerStatistics statistics) async {
    final db = await database;
    try {
      return await db.update(
        'passenger_statistics',
        statistics.toJson(),
        where: 'passenger_id = ?',
        whereArgs: [statistics.passengerId],
      );
    } catch (e) {
      throw Exception('Error updating passenger statistics: $e');
    }
  }

  Future<int> deletePassengerStatistics(String passengerId) async {
    final db = await database;
    try {
      return await db.delete(
        'passenger_statistics',
        where: 'passenger_id = ?',
        whereArgs: [passengerId],
      );
    } catch (e) {
      throw Exception('Error deleting passenger statistics: $e');
    }
  }

  // ========== PHASE 8: ACTIVITY LOG OPERATIONS ==========
  
  Future<String> insertActivityLog(ActivityLog activityLog) async {
    final db = await database;
    try {
      await db.insert(
        'activity_logs',
        activityLog.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return activityLog.id ?? '';
    } catch (e) {
      throw Exception('Error inserting activity log: $e');
    }
  }

  Future<ActivityLog?> getActivityLogById(String id) async {
    final db = await database;
    try {
      final result = await db.query(
        'activity_logs',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (result.isNotEmpty) {
        return ActivityLog.fromJson(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching activity log: $e');
    }
  }

  Future<List<ActivityLog>> getActivityLogsByUser(String userId, {int? limit}) async {
    final db = await database;
    try {
      final result = await db.query(
        'activity_logs',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'created_at DESC',
        limit: limit,
      );
      return result.map((json) => ActivityLog.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching activity logs by user: $e');
    }
  }

  Future<List<ActivityLog>> getActivityLogsByType(String userId, String actionType, {int? limit}) async {
    final db = await database;
    try {
      final result = await db.query(
        'activity_logs',
        where: 'user_id = ? AND action_type = ?',
        whereArgs: [userId, actionType],
        orderBy: 'created_at DESC',
        limit: limit,
      );
      return result.map((json) => ActivityLog.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching activity logs by type: $e');
    }
  }

  Future<List<ActivityLog>> getActivityLogsByRelatedId(String relatedId) async {
    final db = await database;
    try {
      final result = await db.query(
        'activity_logs',
        where: 'related_id = ?',
        whereArgs: [relatedId],
        orderBy: 'created_at DESC',
      );
      return result.map((json) => ActivityLog.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching activity logs by related ID: $e');
    }
  }

  Future<int> deleteActivityLog(String id) async {
    final db = await database;
    try {
      return await db.delete(
        'activity_logs',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw Exception('Error deleting activity log: $e');
    }
  }

  Future<int> deleteActivityLogsOlderThan(String userId, DateTime cutoffDate) async {
    final db = await database;
    try {
      return await db.delete(
        'activity_logs',
        where: 'user_id = ? AND created_at < ?',
        whereArgs: [userId, cutoffDate.toIso8601String()],
      );
    } catch (e) {
      throw Exception('Error deleting old activity logs: $e');
    }
  }

  // ========== PHASE 8: HELPER METHODS ==========
  
  Future<List<Booking>> getBookingsByRidePost(String ridePostId) async {
    final db = await database;
    try {
      final result = await db.query(
        'bookings',
        where: 'ride_post_id = ?',
        whereArgs: [ridePostId],
        orderBy: 'created_at DESC',
      );
      return result.map((json) => Booking.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching bookings by ride post: $e');
    }
  }

  Future<List<Booking>> getBookingsByPassengerRequest(String passengerRequestId) async {
    final db = await database;
    try {
      final result = await db.query(
        'bookings',
        where: 'passenger_request_id = ?',
        whereArgs: [passengerRequestId],
        orderBy: 'created_at DESC',
      );
      return result.map((json) => Booking.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching bookings by passenger request: $e');
    }
  }

  Future<Trip?> getTripByBookingId(String bookingId) async {
    final db = await database;
    try {
      final result = await db.query(
        'trips',
        where: 'booking_id = ?',
        whereArgs: [bookingId],
        limit: 1,
      );

      if (result.isNotEmpty) {
        return Trip.fromJson(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching trip by booking ID: $e');
    }
  }

  Future<Rating?> getRatingByBookingAndReviewer({
    required String bookingId,
    required String reviewerId,
  }) async {
    final db = await database;
    try {
      final result = await db.query(
        'ratings',
        where: 'booking_id = ? AND reviewer_id = ?',
        whereArgs: [bookingId, reviewerId],
        limit: 1,
      );

      if (result.isNotEmpty) {
        return Rating.fromJson(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching rating by booking and reviewer: $e');
    }
  }

  Future<bool> isUserBlocked(String userId, String otherUserId) async {
    // Placeholder for Phase 7 blocked users functionality
    // This will be implemented when Phase 7 blocked_users table is added
    return false;
  }
}
