# Phase 6A Developer Guide - Quick Reference

**For:** Developers implementing UI screens for Rating, Trip Management, and User Reporting  
**Date:** June 1, 2026

---

## 🎯 Quick Start

All backend services, providers, and database operations are **COMPLETE**. You only need to create UI screens and connect them to the existing providers.

---

## 1. Rating System Implementation

### Provider Usage

```dart
import 'package:provider/provider.dart';
import 'package:chalo_chaly/providers/rating_provider.dart';

// In your widget
final ratingProvider = Provider.of<RatingProvider>(context);

// Submit a rating
final result = await ratingProvider.createRating(
  reviewerId: currentUserId,
  reviewedUserId: otherUserId,
  bookingId: bookingId,
  rating: 5, // 1-5
  review: 'Great driver!', // optional
  reviewerName: currentUserName,
);

if (result['success']) {
  // Show success message
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(result['message'])),
  );
} else {
  // Show error
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(result['message'])),
  );
}

// Load user ratings
await ratingProvider.loadUserRatings(userId);
List<Rating> ratings = ratingProvider.userRatings;

// Load rating statistics
await ratingProvider.loadRatingStatistics(userId);
RatingStatistics? stats = ratingProvider.ratingStatistics;

// Display statistics
if (stats != null) {
  print('Average: ${stats.averageRating}');
  print('Total: ${stats.totalRatings}');
  print('Badge: ${stats.ratingBadge}');
  print('Top Rated: ${stats.isTopRated}');
}

// Check if user can rate a booking
bool canRate = await ratingProvider.canRateBooking(bookingId, userId);
```

### UI Screen Example: Rate User Screen

```dart
class RateUserScreen extends StatefulWidget {
  final String bookingId;
  final String reviewedUserId;
  final String reviewedUserName;

  const RateUserScreen({
    Key? key,
    required this.bookingId,
    required this.reviewedUserId,
    required this.reviewedUserName,
  }) : super(key: key);

  @override
  _RateUserScreenState createState() => _RateUserScreenState();
}

class _RateUserScreenState extends State<RateUserScreen> {
  int _rating = 0;
  final TextEditingController _reviewController = TextEditingController();
  bool _isLoading = false;

  Future<void> _submitRating() async {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a rating')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final ratingProvider = Provider.of<RatingProvider>(context, listen: false);

    final result = await ratingProvider.createRating(
      reviewerId: authProvider.currentUser!.id!,
      reviewedUserId: widget.reviewedUserId,
      bookingId: widget.bookingId,
      rating: _rating,
      review: _reviewController.text.trim().isEmpty 
          ? null 
          : _reviewController.text.trim(),
      reviewerName: authProvider.currentUser!.fullName,
    );

    setState(() => _isLoading = false);

    if (result['success']) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'])),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'])),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rate User'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Rate ${widget.reviewedUserName}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            
            // Star Rating
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  icon: Icon(
                    index < _rating ? Icons.star : Icons.star_border,
                    size: 40,
                    color: Colors.amber,
                  ),
                  onPressed: () {
                    setState(() => _rating = index + 1);
                  },
                );
              }),
            ),
            
            const SizedBox(height: 20),
            
            // Review Text
            TextField(
              controller: _reviewController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Write a review (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Submit Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitRating,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Submit Rating'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

### Display Rating Statistics Widget

```dart
class RatingStatsWidget extends StatelessWidget {
  final RatingStatistics stats;

  const RatingStatsWidget({Key? key, required this.stats}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  stats.averageRating.toStringAsFixed(1),
                  style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: List.generate(5, (index) {
                        return Icon(
                          index < stats.averageRating.round()
                              ? Icons.star
                              : Icons.star_border,
                          color: Colors.amber,
                          size: 20,
                        );
                      }),
                    ),
                    Text('${stats.totalRatings} ratings'),
                    Text(stats.ratingBadge),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            _buildRatingBar('5 stars', stats.fiveStars, stats.totalRatings),
            _buildRatingBar('4 stars', stats.fourStars, stats.totalRatings),
            _buildRatingBar('3 stars', stats.threeStars, stats.totalRatings),
            _buildRatingBar('2 stars', stats.twoStars, stats.totalRatings),
            _buildRatingBar('1 star', stats.oneStar, stats.totalRatings),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingBar(String label, int count, int total) {
    final percentage = total > 0 ? count / total : 0.0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          SizedBox(width: 60, child: Text(label)),
          Expanded(
            child: LinearProgressIndicator(
              value: percentage,
              backgroundColor: Colors.grey[300],
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
            ),
          ),
          SizedBox(width: 40, child: Text('$count')),
        ],
      ),
    );
  }
}
```

---

## 2. Trip Management Implementation

### Provider Usage

```dart
import 'package:provider/provider.dart';
import 'package:chalo_chaly/providers/trip_provider.dart';

// In your widget
final tripProvider = Provider.of<TripProvider>(context);

// Create trip (automatically done when booking is confirmed)
final result = await tripProvider.createTrip(
  bookingId: bookingId,
  driverId: driverId,
  passengerId: passengerId,
  route: 'Peshawar → Islamabad',
  travelDate: '2026-06-05',
  travelTime: '10:00 AM',
);

// Start trip (driver only)
final result = await tripProvider.startTrip(
  tripId: tripId,
  driverName: driverName,
);

// Complete trip (driver only)
final result = await tripProvider.completeTrip(
  tripId: tripId,
  driverName: driverName,
);

// Cancel trip
final result = await tripProvider.cancelTrip(
  tripId: tripId,
  cancelledBy: userId,
  cancellationReason: 'Emergency',
  cancellerName: userName,
);

// Load trips
await tripProvider.loadUpcomingTrips(userId, isDriver);
await tripProvider.loadInProgressTrips(userId, isDriver);
await tripProvider.loadCompletedTrips(userId, isDriver);

// Access trips
List<Trip> upcomingTrips = tripProvider.upcomingTrips;
List<Trip> activeTrips = tripProvider.inProgressTrips;
List<Trip> completedTrips = tripProvider.completedTrips;
```

### UI Screen Example: Trip Management Screen

```dart
class TripManagementScreen extends StatefulWidget {
  const TripManagementScreen({Key? key}) : super(key: key);

  @override
  _TripManagementScreenState createState() => _TripManagementScreenState();
}

class _TripManagementScreenState extends State<TripManagementScreen> {
  @override
  void initState() {
    super.initState();
    _loadTrips();
  }

  Future<void> _loadTrips() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final tripProvider = Provider.of<TripProvider>(context, listen: false);
    
    await tripProvider.loadUpcomingTrips(
      authProvider.currentUser!.id!,
      authProvider.isDriver,
    );
    await tripProvider.loadInProgressTrips(
      authProvider.currentUser!.id!,
      authProvider.isDriver,
    );
  }

  Future<void> _startTrip(String tripId) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final tripProvider = Provider.of<TripProvider>(context, listen: false);

    final result = await tripProvider.startTrip(
      tripId: tripId,
      driverName: authProvider.currentUser!.fullName,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result['message'])),
    );

    if (result['success']) {
      _loadTrips();
    }
  }

  Future<void> _completeTrip(String tripId) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final tripProvider = Provider.of<TripProvider>(context, listen: false);

    final result = await tripProvider.completeTrip(
      tripId: tripId,
      driverName: authProvider.currentUser!.fullName,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result['message'])),
    );

    if (result['success']) {
      _loadTrips();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Trips')),
      body: Consumer<TripProvider>(
        builder: (context, tripProvider, child) {
          if (tripProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return DefaultTabController(
            length: 2,
            child: Column(
              children: [
                const TabBar(
                  tabs: [
                    Tab(text: 'Upcoming'),
                    Tab(text: 'In Progress'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildTripList(tripProvider.upcomingTrips, 'upcoming'),
                      _buildTripList(tripProvider.inProgressTrips, 'in_progress'),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTripList(List<Trip> trips, String status) {
    if (trips.isEmpty) {
      return const Center(child: Text('No trips'));
    }

    return ListView.builder(
      itemCount: trips.length,
      itemBuilder: (context, index) {
        final trip = trips[index];
        return Card(
          margin: const EdgeInsets.all(8.0),
          child: ListTile(
            title: Text(trip.route ?? 'Unknown Route'),
            subtitle: Text('${trip.travelDate} at ${trip.travelTime}'),
            trailing: _buildTripActions(trip, status),
          ),
        );
      },
    );
  }

  Widget _buildTripActions(Trip trip, String status) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    if (!authProvider.isDriver) {
      return Text(trip.status.toUpperCase());
    }

    if (status == 'upcoming') {
      return ElevatedButton(
        onPressed: () => _startTrip(trip.id!),
        child: const Text('Start'),
      );
    } else if (status == 'in_progress') {
      return ElevatedButton(
        onPressed: () => _completeTrip(trip.id!),
        child: const Text('Complete'),
      );
    }

    return const SizedBox.shrink();
  }
}
```

---

## 3. User Reporting Implementation

### Provider Usage

```dart
import 'package:provider/provider.dart';
import 'package:chalo_chaly/providers/user_report_provider.dart';
import 'package:chalo_chaly/models/user_report_model.dart';

// In your widget
final reportProvider = Provider.of<UserReportProvider>(context);

// Submit a report
final result = await reportProvider.createReport(
  reporterId: currentUserId,
  reportedUserId: reportedUserId,
  reason: ReportReasons.misbehavior,
  details: 'User was rude and unprofessional',
  reporterName: currentUserName,
);

// Load user's reports
await reportProvider.loadUserReports(userId);
List<UserReport> myReports = reportProvider.userReports;

// Load reports against a user (admin)
await reportProvider.loadReportsAgainstUser(userId);
List<UserReport> reportsAgainst = reportProvider.reportsAgainstUser;

// Check report count
int reportCount = await reportProvider.getReportCount(userId);

// Check if frequently reported
bool isFrequentlyReported = await reportProvider.isFrequentlyReported(userId);
```

### UI Screen Example: Report User Screen

```dart
class ReportUserScreen extends StatefulWidget {
  final String reportedUserId;
  final String reportedUserName;

  const ReportUserScreen({
    Key? key,
    required this.reportedUserId,
    required this.reportedUserName,
  }) : super(key: key);

  @override
  _ReportUserScreenState createState() => _ReportUserScreenState();
}

class _ReportUserScreenState extends State<ReportUserScreen> {
  String? _selectedReason;
  final TextEditingController _detailsController = TextEditingController();
  bool _isLoading = false;

  Future<void> _submitReport() async {
    if (_selectedReason == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a reason')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final reportProvider = Provider.of<UserReportProvider>(context, listen: false);

    final result = await reportProvider.createReport(
      reporterId: authProvider.currentUser!.id!,
      reportedUserId: widget.reportedUserId,
      reason: _selectedReason!,
      details: _detailsController.text.trim().isEmpty 
          ? null 
          : _detailsController.text.trim(),
      reporterName: authProvider.currentUser!.fullName,
    );

    setState(() => _isLoading = false);

    if (result['success']) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'])),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'])),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report User'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Report ${widget.reportedUserName}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            
            // Reason Dropdown
            DropdownButtonFormField<String>(
              value: _selectedReason,
              decoration: const InputDecoration(
                labelText: 'Select Reason',
                border: OutlineInputBorder(),
              ),
              items: ReportReasons.all.map((reason) {
                return DropdownMenuItem(
                  value: reason,
                  child: Text(reason),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => _selectedReason = value);
              },
            ),
            
            const SizedBox(height: 20),
            
            // Details Text
            TextField(
              controller: _detailsController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Additional Details (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Submit Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitReport,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Submit Report'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

## 🔗 Navigation Examples

### Navigate to Rate User Screen

```dart
// After trip completion
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => RateUserScreen(
      bookingId: booking.id!,
      reviewedUserId: booking.driverId, // or passengerId
      reviewedUserName: booking.driverName!, // or passengerName
    ),
  ),
);
```

### Navigate to Report User Screen

```dart
// From user profile or booking details
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => ReportUserScreen(
      reportedUserId: user.id!,
      reportedUserName: user.fullName,
    ),
  ),
);
```

---

## 📊 Integration with Existing Screens

### Update Booking Completion Flow

In `booking_service.dart`, after trip completion, create a trip:

```dart
// After booking is confirmed
final tripProvider = TripProvider();
await tripProvider.createTrip(
  bookingId: booking.id!,
  driverId: booking.driverId,
  passengerId: booking.passengerId,
  route: booking.route!,
  travelDate: booking.travelDate!,
  travelTime: booking.travelTime!,
);
```

### Add Rating Button to Completed Trips

```dart
// In completed trips list
if (trip.isCompleted) {
  ElevatedButton(
    onPressed: () async {
      final canRate = await ratingProvider.canRateBooking(
        trip.bookingId,
        currentUserId,
      );
      
      if (canRate) {
        Navigator.push(context, MaterialPageRoute(...));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('You have already rated this trip')),
        );
      }
    },
    child: const Text('Rate'),
  );
}
```

---

## ⚠️ Important Notes

1. **Always check permissions** before allowing actions (e.g., only drivers can start/complete trips)
2. **Validate user input** before submitting (rating 1-5, reason selected, etc.)
3. **Show loading indicators** during async operations
4. **Handle errors gracefully** with user-friendly messages
5. **Refresh data** after successful operations
6. **Use existing notification system** - notifications are automatically sent

---

## 🎨 UI/UX Recommendations

### Rating Screen
- Large, tappable star icons
- Clear visual feedback on selection
- Optional review field (not required)
- Confirmation before submission
- Success message after submission

### Trip Management
- Clear status indicators (upcoming, in progress, completed)
- Easy-to-tap action buttons
- Confirmation dialogs for important actions
- Real-time status updates
- Trip history with filters

### Report Screen
- Clear reason categories
- Optional details field
- Warning about false reports
- Confirmation before submission
- Thank you message after submission

---

## 🔧 Troubleshooting

### Rating not saving
- Check if trip is completed
- Verify user hasn't already rated
- Check booking ID is valid

### Trip status not updating
- Ensure user is the driver
- Check trip is in correct status for action
- Verify trip ID is valid

### Report not submitting
- Check user isn't reporting themselves
- Verify no duplicate report exists
- Ensure reason is selected

---

## 📞 Support

For questions or issues:
1. Check [PHASE_6A_IMPLEMENTATION_SUMMARY.md](./PHASE_6A_IMPLEMENTATION_SUMMARY.md)
2. Review service layer code for business logic
3. Check provider methods for state management
4. Refer to model classes for data structure

---

**Happy Coding! 🚀**

