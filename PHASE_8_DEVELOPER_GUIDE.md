# Phase 8 Developer Guide - Trip Management & User Convenience

**Project:** Chalo Chaly  
**Phase:** 8 - Ride Cancellation, Favorites, Ride History & Trip Management  
**Date:** June 1, 2026

---

## 📚 Table of Contents

1. [Overview](#overview)
2. [Architecture](#architecture)
3. [Services Guide](#services-guide)
4. [Providers Guide](#providers-guide)
5. [Database Operations](#database-operations)
6. [Integration Guide](#integration-guide)
7. [Usage Examples](#usage-examples)
8. [Best Practices](#best-practices)
9. [Troubleshooting](#troubleshooting)

---

## Overview

Phase 8 implements the final trip management and user convenience features:

- **Cancellation System**: Driver/passenger cancellation with seat restoration
- **Favorites System**: Save favorite drivers/passengers
- **Ride History**: Permanent storage of all trips
- **Statistics**: Driver and passenger performance tracking
- **Activity Logging**: Track all important actions
- **Rebook System**: Quick rebooking from history

---

## Architecture

### Layer Structure

```
UI Layer (Screens/Widgets)
    ↓
Provider Layer (State Management)
    ↓
Service Layer (Business Logic)
    ↓
Database Layer (Data Persistence)
```

### Components

**Models (6 files)**
- FavoriteUser
- RideHistory
- DriverStatistics
- PassengerStatistics
- ActivityLog
- CancellationReasons

**Services (6 files)**
- CancellationService
- FavoritesService
- RideHistoryService
- StatisticsService
- ActivityLogService
- RebookService

**Providers (6 files)**
- CancellationProvider
- FavoritesProvider
- RideHistoryProvider
- StatisticsProvider
- ActivityLogProvider
- RebookProvider

---

## Services Guide

### 1. CancellationService

**Purpose:** Handle ride, booking, and request cancellations

**Key Methods:**

```dart
// Cancel a ride (driver)
Future<bool> cancelRide({
  required String rideId,
  required String driverId,
  required String cancellationReason,
})

// Cancel a booking (passenger)
Future<bool> cancelBooking({
  required String bookingId,
  required String passengerId,
  required String cancellationReason,
})

// Cancel a passenger request
Future<bool> cancelPassengerRequest({
  required String requestId,
  required String passengerId,
  required String cancellationReason,
})
```

**Features:**
- Automatic seat restoration
- Notification to affected users
- Activity logging
- Trip status updates

---

### 2. FavoritesService

**Purpose:** Manage user favorites

**Key Methods:**

```dart
// Add favorite
Future<String?> addFavorite({
  required String userId,
  required String favoriteUserId,
})

// Remove favorite
Future<bool> removeFavorite({
  required String userId,
  required String favoriteUserId,
})

// Check if favorited
Future<bool> isFavorite({
  required String userId,
  required String favoriteUserId,
})

// Get all favorites
Future<List<FavoriteUser>> getFavorites({
  required String userId,
})
```

**Features:**
- Prevent self-favoriting
- Block integration
- Separate driver/passenger lists
- Search functionality


### 3. RideHistoryService

**Purpose:** Manage permanent ride history

**Key Methods:**

```dart
// Create history from trip
Future<String?> createHistoryFromTrip({
  required String tripId,
})

// Get history
Future<List<RideHistory>> getHistory({
  required String userId,
  String? userType,
})

// Search history
Future<List<RideHistory>> searchHistory({
  required String userId,
  required String query,
  String? userType,
})

// Get history count
Future<Map<String, int>> getHistoryCount({
  required String userId,
  String? userType,
})
```

**Features:**
- Automatic creation on trip completion
- Filter by status
- Search by route
- Date range filtering
- Statistics calculation

---

### 4. StatisticsService

**Purpose:** Track driver and passenger statistics

**Key Methods:**

```dart
// Initialize statistics
Future<String?> initializeDriverStatistics({
  required String driverId,
})

// Update on trip complete
Future<bool> updateDriverStatsOnTripComplete({
  required String driverId,
  required int seatsBooked,
  required int fareAmount,
  double? rating,
})

// Calculate earnings
Future<int> calculateEarnings({
  required String driverId,
  DateTime? startDate,
  DateTime? endDate,
})

// Recalculate from history
Future<bool> recalculateStatistics({
  required String userId,
  required String userType,
})
```

**Features:**
- Automatic updates
- Earnings tracking
- Performance levels
- Acceptance rate
- Response time

---

### 5. ActivityLogService

**Purpose:** Log all important user actions

**Key Methods:**

```dart
// Log activity
Future<String?> logActivity({
  required String userId,
  required String actionType,
  required String actionDetails,
  String? relatedId,
  Map<String, dynamic>? metadata,
})

// Get activities
Future<List<ActivityLog>> getUserActivities({
  required String userId,
  int? limit,
})

// Search activities
Future<List<ActivityLog>> searchActivities({
  required String userId,
  required String query,
})
```

**Activity Types:**
- ride_posted, ride_cancelled, ride_completed
- booking_created, booking_confirmed, booking_cancelled
- rating_submitted
- user_blocked, user_reported
- favorite_added, favorite_removed

---

### 6. RebookService

**Purpose:** Enable quick rebooking from history

**Key Methods:**

```dart
// Get ride data for rebook
Future<Map<String, dynamic>?> getRideDataForRebook({
  required String historyId,
})

// Search similar rides
Future<List<RidePost>> searchSimilarRides({
  required String historyId,
})

// Get frequent routes
Future<List<Map<String, dynamic>>> getFrequentRoutes({
  required String userId,
  required String userType,
  int limit = 5,
})

// Get suggested fare
Future<int?> getSuggestedFare({
  required String fromCity,
  required String toCity,
  required String userId,
})
```

**Features:**
- Auto-fill from history
- Suggested fares
- Frequent routes
- Similar ride search

---

## Providers Guide

### Using Providers

**1. Add to main.dart:**

```dart
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => CancellationProvider()),
    ChangeNotifierProvider(create: (_) => FavoritesProvider()),
    ChangeNotifierProvider(create: (_) => RideHistoryProvider()),
    ChangeNotifierProvider(create: (_) => StatisticsProvider()),
    ChangeNotifierProvider(create: (_) => ActivityLogProvider()),
    ChangeNotifierProvider(create: (_) => RebookProvider()),
  ],
  child: MyApp(),
)
```

**2. Access in widgets:**

```dart
// Get provider
final cancellationProvider = Provider.of<CancellationProvider>(context);

// Or use Consumer
Consumer<CancellationProvider>(
  builder: (context, provider, child) {
    return Text(provider.successMessage ?? '');
  },
)
```

---

## Database Operations

### Phase 8 Tables

**1. favorites**
- Stores user favorites
- Unique constraint on (user_id, favorite_user_id)
- Indexed on user_id and favorite_user_id

**2. ride_history**
- Permanent trip storage
- Includes ratings and cancellation details
- Indexed on driver_id, passenger_id, status, travel_date

**3. driver_statistics**
- Driver performance metrics
- Unique constraint on driver_id
- Auto-calculated fields

**4. passenger_statistics**
- Passenger reliability metrics
- Unique constraint on passenger_id
- Success rate calculation

**5. activity_logs**
- Action tracking
- Indexed on user_id, action_type, created_at
- Supports metadata

### Database Methods

**Favorites:**
```dart
insertFavorite(FavoriteUser)
getFavoritesByUser(String userId)
isFavorite(String userId, String favoriteUserId)
deleteFavorite(String userId, String favoriteUserId)
```

**Ride History:**
```dart
insertRideHistory(RideHistory)
getRideHistoryById(String id)
getRideHistoryByDriver(String driverId)
getRideHistoryByPassenger(String passengerId)
```

**Statistics:**
```dart
insertDriverStatistics(DriverStatistics)
getDriverStatistics(String driverId)
updateDriverStatistics(DriverStatistics)
```

**Activity Logs:**
```dart
insertActivityLog(ActivityLog)
getActivityLogsByUser(String userId, {int? limit})
getActivityLogsByType(String userId, String actionType)
```

---

## Integration Guide

### 1. Cancellation Integration

**With Booking System:**

```dart
// When passenger cancels booking
await cancellationProvider.cancelBooking(
  bookingId: booking.id,
  passengerId: currentUserId,
  cancellationReason: selectedReason,
);

// Seats are automatically restored
// Driver is notified
// Activity is logged
```

**With Trip System:**

```dart
// When driver cancels ride
await cancellationProvider.cancelRide(
  rideId: ride.id,
  driverId: currentUserId,
  cancellationReason: selectedReason,
);

// All bookings are cancelled
// Passengers are notified
// Trip status updated
```

---

### 2. History Integration

**On Trip Completion:**

```dart
// Automatically create history
await rideHistoryService.createHistoryFromTrip(
  tripId: trip.id,
);

// History includes:
// - Trip details
// - Ratings (if available)
// - Fare information
// - Vehicle details
```

---

### 3. Statistics Integration

**On Trip Completion:**

```dart
// Update driver stats
await statisticsProvider.updateDriverStatsOnTripComplete(
  driverId: driver.id,
  seatsBooked: booking.requestedSeats,
  fareAmount: totalFare,
  rating: driverRating,
);

// Update passenger stats
await statisticsProvider.updatePassengerStatsOnTripComplete(
  passengerId: passenger.id,
  rating: passengerRating,
);
```

**On Trip Cancellation:**

```dart
// Update driver stats
await statisticsProvider.updateDriverStatsOnTripCancel(
  driverId: driver.id,
);

// Update passenger stats
await statisticsProvider.updatePassengerStatsOnTripCancel(
  passengerId: passenger.id,
);
```

---

## Usage Examples

### Example 1: Cancel Booking

```dart
// In cancel_booking_screen.dart
class CancelBookingScreen extends StatefulWidget {
  final Booking booking;
  
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CancellationProvider>(context);
    
    return Scaffold(
      body: Column(
        children: [
          // Reason selector
          DropdownButton<String>(
            items: CancellationReasons.passengerReasons
              .map((r) => DropdownMenuItem(value: r, child: Text(r)))
              .toList(),
            onChanged: (value) => setState(() => selectedReason = value),
          ),
          
          // Cancel button
          ElevatedButton(
            onPressed: () async {
              final success = await provider.cancelBooking(
                bookingId: booking.id!,
                passengerId: currentUser.id!,
                cancellationReason: selectedReason!,
              );
              
              if (success) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(provider.successMessage!)),
                );
              }
            },
            child: Text('Cancel Booking'),
          ),
        ],
      ),
    );
  }
}
```


### Example 2: Add to Favorites

```dart
// In user_profile_screen.dart
IconButton(
  icon: Icon(
    isFavorite ? Icons.favorite : Icons.favorite_border,
    color: isFavorite ? Colors.red : null,
  ),
  onPressed: () async {
    final provider = Provider.of<FavoritesProvider>(context, listen: false);
    
    final added = await provider.toggleFavorite(
      userId: currentUser.id!,
      favoriteUserId: viewedUser.id!,
    );
    
    setState(() => isFavorite = added);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added ? 'Added to favorites' : 'Removed from favorites',
        ),
      ),
    );
  },
)
```

---

### Example 3: Display Ride History

```dart
// In ride_history_screen.dart
class RideHistoryScreen extends StatefulWidget {
  @override
  _RideHistoryScreenState createState() => _RideHistoryScreenState();
}

class _RideHistoryScreenState extends State<RideHistoryScreen> {
  @override
  void initState() {
    super.initState();
    final provider = Provider.of<RideHistoryProvider>(context, listen: false);
    provider.loadHistory(
      userId: currentUser.id!,
      userType: currentUser.userType,
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Consumer<RideHistoryProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return Center(child: CircularProgressIndicator());
        }
        
        return ListView.builder(
          itemCount: provider.history.length,
          itemBuilder: (context, index) {
            final history = provider.history[index];
            return RideHistoryCard(history: history);
          },
        );
      },
    );
  }
}
```

---

### Example 4: Display Statistics

```dart
// In driver_statistics_screen.dart
class DriverStatisticsScreen extends StatefulWidget {
  @override
  _DriverStatisticsScreenState createState() => _DriverStatisticsScreenState();
}

class _DriverStatisticsScreenState extends State<DriverStatisticsScreen> {
  @override
  void initState() {
    super.initState();
    final provider = Provider.of<StatisticsProvider>(context, listen: false);
    provider.loadDriverStats(currentUser.id!);
  }
  
  @override
  Widget build(BuildContext context) {
    return Consumer<StatisticsProvider>(
      builder: (context, provider, child) {
        final stats = provider.driverStats;
        
        if (stats == null) {
          return Center(child: Text('No statistics available'));
        }
        
        return Column(
          children: [
            StatisticsCard(
              title: 'Completed Trips',
              value: stats.completedTrips.toString(),
              icon: Icons.check_circle,
            ),
            StatisticsCard(
              title: 'Average Rating',
              value: stats.averageRating.toStringAsFixed(1),
              icon: Icons.star,
            ),
            StatisticsCard(
              title: 'Total Earnings',
              value: 'Rs ${provider.totalEarnings}',
              icon: Icons.attach_money,
            ),
            StatisticsCard(
              title: 'Performance Level',
              value: stats.performanceLevel,
              icon: Icons.trending_up,
            ),
          ],
        );
      },
    );
  }
}
```

---

### Example 5: Rebook Trip

```dart
// In trip_details_screen.dart
ElevatedButton(
  onPressed: () async {
    final provider = Provider.of<RebookProvider>(context, listen: false);
    
    // Load ride data
    await provider.loadRideDataForRebook(history.id!);
    
    if (provider.rideDataForRebook != null) {
      // Navigate to search with pre-filled data
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SearchRidesScreen(
            fromCity: provider.rideDataForRebook!['from_city'],
            toCity: provider.rideDataForRebook!['to_city'],
            travelDate: provider.rideDataForRebook!['travel_date'],
            seatsNeeded: provider.rideDataForRebook!['seats_needed'],
          ),
        ),
      );
    }
  },
  child: Text('Book Again'),
)
```

---

## Best Practices

### 1. Error Handling

**Always handle errors:**

```dart
try {
  final success = await cancellationService.cancelRide(...);
  if (!success) {
    // Handle failure
    showErrorDialog('Failed to cancel ride');
  }
} catch (e) {
  // Handle exception
  showErrorDialog('Error: ${e.toString()}');
}
```

---

### 2. Loading States

**Show loading indicators:**

```dart
if (provider.isLoading) {
  return Center(child: CircularProgressIndicator());
}
```

---

### 3. Message Handling

**Clear messages after display:**

```dart
if (provider.successMessage != null) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(provider.successMessage!)),
    );
    provider.clearMessages();
  });
}
```

---

### 4. Data Validation

**Validate before operations:**

```dart
if (cancellationReason == null || cancellationReason.isEmpty) {
  showErrorDialog('Please select a cancellation reason');
  return;
}
```

---

### 5. Optimistic Updates

**Update UI immediately, revert on failure:**

```dart
setState(() => isFavorite = !isFavorite);

final success = await favoritesService.toggleFavorite(...);

if (!success) {
  setState(() => isFavorite = !isFavorite); // Revert
}
```

---

## Troubleshooting

### Issue 1: Seats Not Restored

**Problem:** Seats not restored after booking cancellation

**Solution:**
- Check booking status is 'confirmed' or 'accepted'
- Verify ride_post_id is not null
- Check database update logs
- Ensure _restoreSeats() is called

---

### Issue 2: Statistics Not Updating

**Problem:** Statistics not updating after trip completion

**Solution:**
- Verify statistics record exists (initialize if needed)
- Check trip status is 'completed'
- Verify rating is passed correctly
- Call recalculateStatistics() if needed

---

### Issue 3: History Not Created

**Problem:** Ride history not created on trip completion

**Solution:**
- Verify trip exists and is completed
- Check booking exists
- Ensure createHistoryFromTrip() is called
- Check database insert logs

---

### Issue 4: Favorites Not Showing

**Problem:** Favorites list is empty

**Solution:**
- Verify user_id is correct
- Check database query
- Ensure loadFavorites() is called
- Check favorite_user_type filter

---

### Issue 5: Activity Logs Missing

**Problem:** Activity logs not appearing

**Solution:**
- Verify logActivity() is called
- Check user_id is correct
- Ensure action_type is valid
- Check database insert

---

## Performance Tips

### 1. Pagination

**Load history in pages:**

```dart
Future<List<RideHistory>> loadHistoryPage({
  required String userId,
  required int page,
  int pageSize = 20,
}) async {
  final offset = page * pageSize;
  // Implement pagination in database query
}
```

---

### 2. Caching

**Cache frequently accessed data:**

```dart
class StatisticsProvider {
  DateTime? _lastStatsUpdate;
  
  Future<void> loadDriverStats(String driverId) async {
    // Only reload if cache is old
    if (_lastStatsUpdate != null &&
        DateTime.now().difference(_lastStatsUpdate!) < Duration(minutes: 5)) {
      return;
    }
    
    // Load stats
    _lastStatsUpdate = DateTime.now();
  }
}
```

---

### 3. Lazy Loading

**Load details on demand:**

```dart
// Load list first
await provider.loadHistory(userId: userId);

// Load details when user taps
onTap: () async {
  final details = await provider.getHistoryById(history.id!);
  // Show details
}
```

---

### 4. Batch Operations

**Batch database operations:**

```dart
// Instead of multiple inserts
for (var log in logs) {
  await db.insert('activity_logs', log.toJson());
}

// Use batch
final batch = db.batch();
for (var log in logs) {
  batch.insert('activity_logs', log.toJson());
}
await batch.commit();
```

---

## Testing Guide

### Unit Tests

**Test services:**

```dart
test('cancelRide should cancel ride and notify passengers', () async {
  final service = CancellationService();
  
  final success = await service.cancelRide(
    rideId: 'test-ride-id',
    driverId: 'test-driver-id',
    cancellationReason: 'Vehicle Issue',
  );
  
  expect(success, true);
  // Verify notifications sent
  // Verify ride status updated
});
```

---

### Integration Tests

**Test complete workflows:**

```dart
testWidgets('Cancel booking flow', (tester) async {
  await tester.pumpWidget(MyApp());
  
  // Navigate to booking
  await tester.tap(find.text('My Bookings'));
  await tester.pumpAndSettle();
  
  // Tap cancel
  await tester.tap(find.text('Cancel'));
  await tester.pumpAndSettle();
  
  // Select reason
  await tester.tap(find.text('Plan Changed'));
  await tester.pumpAndSettle();
  
  // Confirm
  await tester.tap(find.text('Confirm Cancellation'));
  await tester.pumpAndSettle();
  
  // Verify success message
  expect(find.text('Booking cancelled successfully'), findsOneWidget);
});
```

---

## Summary

Phase 8 provides comprehensive trip management and user convenience features:

✅ **Cancellation System** - Complete with seat restoration  
✅ **Favorites System** - Save favorite users  
✅ **Ride History** - Permanent trip storage  
✅ **Statistics** - Performance tracking  
✅ **Activity Logging** - Action tracking  
✅ **Rebook System** - Quick rebooking  

All services are production-ready with proper error handling, validation, and integration points.

---

**For Questions or Issues:**
- Check this guide first
- Review service documentation
- Check database schema
- Test with sample data
- Review integration points

**Last Updated:** June 1, 2026
