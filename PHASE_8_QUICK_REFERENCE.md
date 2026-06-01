# Phase 8 Quick Reference Guide

**Quick access to common Phase 8 operations**

---

## 🚀 Quick Start

### Add Providers to main.dart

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

---

## 🔥 Common Operations

### Cancel a Ride (Driver)

```dart
final provider = Provider.of<CancellationProvider>(context, listen: false);

await provider.cancelRide(
  rideId: ride.id!,
  driverId: currentUser.id!,
  cancellationReason: 'Vehicle Issue',
);
```

### Cancel a Booking (Passenger)

```dart
final provider = Provider.of<CancellationProvider>(context, listen: false);

await provider.cancelBooking(
  bookingId: booking.id!,
  passengerId: currentUser.id!,
  cancellationReason: 'Plan Changed',
);
```

### Add to Favorites

```dart
final provider = Provider.of<FavoritesProvider>(context, listen: false);

await provider.addFavorite(
  userId: currentUser.id!,
  favoriteUserId: otherUser.id!,
);
```

### Toggle Favorite

```dart
final provider = Provider.of<FavoritesProvider>(context, listen: false);

final isNowFavorite = await provider.toggleFavorite(
  userId: currentUser.id!,
  favoriteUserId: otherUser.id!,
);
```

### Load Ride History

```dart
final provider = Provider.of<RideHistoryProvider>(context, listen: false);

await provider.loadHistory(
  userId: currentUser.id!,
  userType: currentUser.userType,
);

// Access: provider.history
// Completed: provider.completedTrips
// Cancelled: provider.cancelledTrips
```

### Load Driver Statistics

```dart
final provider = Provider.of<StatisticsProvider>(context, listen: false);

await provider.loadDriverStats(currentUser.id!);

// Access: provider.driverStats
// Earnings: provider.totalEarnings
// Monthly: provider.monthlyEarnings
```

### Load Passenger Statistics

```dart
final provider = Provider.of<StatisticsProvider>(context, listen: false);

await provider.loadPassengerStats(currentUser.id!);

// Access: provider.passengerStats
```

### Load Recent Activities

```dart
final provider = Provider.of<ActivityLogProvider>(context, listen: false);

await provider.loadRecentActivities(
  userId: currentUser.id!,
  limit: 20,
);

// Access: provider.activities
```

### Get Rebook Data

```dart
final provider = Provider.of<RebookProvider>(context, listen: false);

await provider.loadRideDataForRebook(historyId);

// Access: provider.rideDataForRebook
// Contains: from_city, to_city, travel_date, etc.
```

---

## 📊 Display Data

### Show Favorites List

```dart
Consumer<FavoritesProvider>(
  builder: (context, provider, child) {
    if (provider.isLoading) {
      return CircularProgressIndicator();
    }
    
    return ListView.builder(
      itemCount: provider.favorites.length,
      itemBuilder: (context, index) {
        final favorite = provider.favorites[index];
        return ListTile(
          title: Text(favorite.favoriteUserName ?? ''),
          subtitle: Text(favorite.favoriteUserMobile ?? ''),
          trailing: IconButton(
            icon: Icon(Icons.delete),
            onPressed: () => provider.removeFavorite(
              userId: currentUser.id!,
              favoriteUserId: favorite.favoriteUserId,
            ),
          ),
        );
      },
    );
  },
)
```

### Show Ride History

```dart
Consumer<RideHistoryProvider>(
  builder: (context, provider, child) {
    return ListView.builder(
      itemCount: provider.history.length,
      itemBuilder: (context, index) {
        final history = provider.history[index];
        return Card(
          child: ListTile(
            title: Text(history.route),
            subtitle: Text(history.travelDate),
            trailing: Chip(
              label: Text(history.status),
              backgroundColor: history.isCompleted 
                ? Colors.green 
                : Colors.red,
            ),
          ),
        );
      },
    );
  },
)
```

### Show Driver Statistics

```dart
Consumer<StatisticsProvider>(
  builder: (context, provider, child) {
    final stats = provider.driverStats;
    
    if (stats == null) return Text('No stats');
    
    return Column(
      children: [
        Text('Completed Trips: ${stats.completedTrips}'),
        Text('Average Rating: ${stats.averageRating.toStringAsFixed(1)}'),
        Text('Total Earnings: Rs ${provider.totalEarnings}'),
        Text('Performance: ${stats.performanceLevel}'),
      ],
    );
  },
)
```

---

## 🎨 UI Patterns

### Cancellation Dialog

```dart
showDialog(
  context: context,
  builder: (context) => AlertDialog(
    title: Text('Cancel Booking'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Select cancellation reason:'),
        DropdownButton<String>(
          items: CancellationReasons.passengerReasons
            .map((r) => DropdownMenuItem(value: r, child: Text(r)))
            .toList(),
          onChanged: (value) => setState(() => selectedReason = value),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text('Cancel'),
      ),
      ElevatedButton(
        onPressed: () async {
          await provider.cancelBooking(...);
          Navigator.pop(context);
        },
        child: Text('Confirm'),
      ),
    ],
  ),
);
```

### Favorite Button

```dart
IconButton(
  icon: Icon(
    isFavorite ? Icons.favorite : Icons.favorite_border,
    color: isFavorite ? Colors.red : null,
  ),
  onPressed: () async {
    final added = await provider.toggleFavorite(
      userId: currentUser.id!,
      favoriteUserId: otherUser.id!,
    );
    setState(() => isFavorite = added);
  },
)
```

### Rebook Button

```dart
ElevatedButton.icon(
  icon: Icon(Icons.refresh),
  label: Text('Book Again'),
  onPressed: () async {
    await provider.loadRideDataForRebook(history.id!);
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SearchRidesScreen(
          fromCity: provider.rideDataForRebook!['from_city'],
          toCity: provider.rideDataForRebook!['to_city'],
        ),
      ),
    );
  },
)
```

---

## 🔍 Search & Filter

### Search History

```dart
final results = await provider.searchHistory(
  userId: currentUser.id!,
  query: 'Peshawar',
  userType: currentUser.userType,
);
```

### Filter by Date Range

```dart
final results = await provider.getHistoryByDateRange(
  userId: currentUser.id!,
  startDate: DateTime(2026, 1, 1),
  endDate: DateTime(2026, 12, 31),
  userType: currentUser.userType,
);
```

### Search Favorites

```dart
final results = await provider.searchFavorites(
  userId: currentUser.id!,
  query: 'Ali',
);
```

### Search Activities

```dart
final results = await provider.searchActivities(
  userId: currentUser.id!,
  query: 'booking',
);
```

---

## 🔔 Notifications

### After Cancellation

```dart
if (provider.successMessage != null) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(provider.successMessage!)),
  );
  provider.clearMessages();
}
```

### Error Handling

```dart
if (provider.errorMessage != null) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(provider.errorMessage!),
      backgroundColor: Colors.red,
    ),
  );
  provider.clearError();
}
```

---

## 📈 Statistics Updates

### On Trip Completion

```dart
// Update driver stats
await statisticsProvider.updateDriverStatsOnTripComplete(
  driverId: driver.id!,
  seatsBooked: booking.requestedSeats,
  fareAmount: totalFare,
  rating: driverRating,
);

// Update passenger stats
await statisticsProvider.updatePassengerStatsOnTripComplete(
  passengerId: passenger.id!,
  rating: passengerRating,
);

// Create history
await rideHistoryService.createHistoryFromTrip(
  tripId: trip.id!,
);
```

### On Trip Cancellation

```dart
// Update driver stats
await statisticsProvider.updateDriverStatsOnTripCancel(
  driverId: driver.id!,
);

// Update passenger stats
await statisticsProvider.updatePassengerStatsOnTripCancel(
  passengerId: passenger.id!,
);
```

---

## 🎯 Activity Types

```dart
ActivityTypes.ridePosted
ActivityTypes.rideCancelled
ActivityTypes.rideCompleted
ActivityTypes.bookingCreated
ActivityTypes.bookingConfirmed
ActivityTypes.bookingCancelled
ActivityTypes.bookingRejected
ActivityTypes.ratingSubmitted
ActivityTypes.requestPosted
ActivityTypes.requestCancelled
ActivityTypes.tripStarted
ActivityTypes.tripCompleted
ActivityTypes.tripCancelled
ActivityTypes.userBlocked
ActivityTypes.userUnblocked
ActivityTypes.userReported
ActivityTypes.favoriteAdded
ActivityTypes.favoriteRemoved
```

---

## 🛠️ Cancellation Reasons

### Driver Reasons

```dart
CancellationReasons.vehicleIssue
CancellationReasons.personalEmergency
CancellationReasons.routeChanged
CancellationReasons.scheduleChanged
CancellationReasons.other
```

### Passenger Reasons

```dart
CancellationReasons.planChanged
CancellationReasons.foundAlternative
CancellationReasons.emergencyOccurred
CancellationReasons.driverIssue
CancellationReasons.priceIssue
CancellationReasons.other
```

---

## 💾 Database Direct Access

### Get Favorites

```dart
final favorites = await DatabaseHelper().getFavoritesByUser(userId);
```

### Get Ride History

```dart
final history = await DatabaseHelper().getRideHistoryByDriver(driverId);
```

### Get Statistics

```dart
final stats = await DatabaseHelper().getDriverStatistics(driverId);
```

### Get Activity Logs

```dart
final logs = await DatabaseHelper().getActivityLogsByUser(userId, limit: 20);
```

---

## 🔄 Recalculate Statistics

```dart
await statisticsProvider.recalculateStatistics(
  userId: currentUser.id!,
  userType: currentUser.userType,
);
```

---

## 🧹 Cleanup

### Delete Old Activity Logs

```dart
final deletedCount = await activityLogProvider.deleteOldActivities(
  userId: currentUser.id!,
  daysToKeep: 90, // Keep last 90 days
);
```

---

**For detailed documentation, see:**
- PHASE_8_DEVELOPER_GUIDE.md
- PHASE_8_IMPLEMENTATION_SUMMARY.md
- PHASE_8_STATUS.md
